pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

Kirigami.ScrollablePage {
    id: root
    property var file

    header: Kirigami.AbstractApplicationHeader {
        id: variantsHeader

        preferredHeight: headerLayout.implicitHeight + topPadding + bottomPadding

        topPadding: Kirigami.Units.smallSpacing
        bottomPadding: Kirigami.Units.smallSpacing

        RowLayout {
            id: headerLayout
            anchors.fill: parent

            Kirigami.Heading {
                text: KI18n.i18n("Variants")
            }
            Kirigami.Badge {
                id: duplicateIndicator
                property list<string> duplicates: []
                icon.source: "dialog-warning"
                visible: duplicates.length != 0
                background: Item {}
                Controls.ToolTip.text: KI18n.i18n("Duplicate variants: %1\nMultiple variants with the same id will overwrite each other.", duplicates.join(", "))
                Connections {
                    target: root.file.variants
                    function onRowsInserted() {
                        duplicateIndicator.updateDuplicates();
                    }
                    function onRowsRemoved() {
                        duplicateIndicator.updateDuplicates();
                    }
                    function onDataChanged() {
                        duplicateIndicator.updateDuplicates();
                    }
                    function onModelReset() {
                        duplicateIndicator.updateDuplicates();
                    }
                }
                function updateDuplicates() {
                    const model = root.file.variants;
                    const seen = new Set();
                    const dupes = new Set();

                    for (let i = 0; i < model.count(); i++) {
                        const id = model.get(i).id;
                        if (seen.has(id)) {
                            dupes.add(id);
                        }
                        seen.add(id);
                    }

                    duplicates = Array.from(dupes);
                }
            }
            Item {
                Layout.fillWidth: true
            }
            Controls.Button {
                text: enabled ? KI18n.i18n("Reload from opened file") : KI18n.i18n("No file path to load from")
                display: Controls.AbstractButton.IconOnly
                icon.name: "reload"
                Controls.ToolTip.text: text
                Controls.ToolTip.visible: hovered
                enabled: root.file.path
                onClicked: root.file.load(root.file.path)
            }
        }
    }

    background: Rectangle {
        color: Kirigami.Theme.alternateBackgroundColor
    }
    Component {
        id: delegateComponent
        Item {
            id: listItemRoot

            required property int index
            required property var modelData
            required property var variant
            property string title: variant.id
            property string subtitle: variant.name

            width: mainList.width - mainList.leftMargin - mainList.rightMargin
            height: listItem.implicitHeight

            Controls.ItemDelegate {
                id: listItem
                implicitHeight: Kirigami.Units.gridUnit * 2.5
                anchors.fill: listItemRoot
                // Padding begone!
                topInset: 0
                bottomInset: 0
                topPadding: 0
                bottomPadding: 0

                onClicked: {
                    mainList.currentIndex = listItemRoot.index;
                    mainList.forceActiveFocus();
                }
                highlighted: listItemRoot.ListView.isCurrentItem
                contentItem: RowLayout {
                    width: listItem.width - Kirigami.Units.iconSizes.small * 2
                    Kirigami.ListItemDragHandle {
                        listItem: listItem
                        listView: mainList
                        onMoveRequested: (oldIndex, newIndex) => {
                            // console.log('!!!', oldIndex, newIndex);
                            undoStack.moveElement(mainList.model, oldIndex, newIndex);
                        }
                        // onDropped: (oldIndex, newIndex) => {
                        //     console.log(">>>", oldIndex, newIndex);
                        // }
                    }

                    Kirigami.TitleSubtitle {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        title: listItemRoot.title
                        subtitle: listItemRoot.subtitle
                        color: duplicateIndicator.duplicates.includes(title) ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor
                        selected: listItem.highlighted || listItem.down
                        font: listItem.font
                    }
                }
                RowLayout {
                    anchors.right: listItem.right
                    anchors.rightMargin: Kirigami.Units.smallSpacing
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    z: parent.z + 1
                    visible: listItem.hovered

                    Controls.Button {
                        icon.name: "edit-rename"
                        text: KI18n.i18n("Rename")
                        Controls.ToolTip.text: text
                        Controls.ToolTip.visible: hovered
                        Controls.ToolTip.delay: Kirigami.Units.toolTipDelay

                        onClicked: popup.open()
                        icon.height: Kirigami.Units.iconSizes.small
                        display: Controls.AbstractButton.IconOnly
                    }
                    Controls.Button {
                        icon.name: "edit-delete-remove"
                        text: KI18n.i18n("Delete")
                        Controls.ToolTip.text: text
                        Controls.ToolTip.visible: hovered
                        Controls.ToolTip.delay: Kirigami.Units.toolTipDelay

                        onClicked: undoStack.removeVariant(root.file.variants, listItemRoot.index)
                        icon.height: Kirigami.Units.iconSizes.small
                        display: Controls.AbstractButton.IconOnly
                    }
                }
            }

            Controls.Popup {
                id: popup
                width: parent.width
                height: parent.height

                onVisibleChanged: {
                    if (visible == true) {
                        editField.forceActiveFocus();
                    } else {
                        undoStack.editText(root.file.variants.get(listItemRoot.index), "id", editField.text);
                        duplicateIndicator.updateDuplicates()
                    }
                }

                contentItem: Kirigami.ActionTextField {
                    id: editField
                    anchors.fill: parent
                    text: listItemRoot.variant.id
                    width: parent.width
                    height: parent.height
                    onAccepted: popup.close()
                }
            }
        }
    }
    ListView {
        id: mainList
        model: root.file.variants
        delegate: delegateComponent
        clip: true
        topMargin: Kirigami.Units.smallSpacing
        onCurrentIndexChanged: root.file.variantIndex = currentIndex
        Connections {
            target: root.file
            function onVariantChanged() {
                mainList.currentIndex = root.file.variantIndex;
            }
        }
        keyNavigationEnabled: true
        highlightFollowsCurrentItem: true
    }

    footer: ColumnLayout {
        Kirigami.Separator {
            Layout.fillWidth: true
        }
        Kirigami.ActionTextField {
            id: field
            placeholderText: KI18n.i18n("Variant ID")
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            rightActions: Kirigami.Action {
                icon.name: "document-send"
                text: KI18n.i18n("Add variant")
                tooltip: text
                onTriggered: field.addVariant()
            }
            onAccepted: {
                addVariant();
                focus = false;
            }
            function addVariant() {
                if (field.text) {
                    undoStack.addVariant(root.file.variants, field.text);
                    field.text = "";
                }
            }
        }
    }
}
