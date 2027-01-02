pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

Kirigami.ScrollablePage {
    id: page
    required property var layoutList
    property int currentIndex: 0

    function destructive(name, action) {
        destructiveDialog.name = name;
        destructiveDialog.action = action;
        destructiveDialog.open();
    }

    Kirigami.PromptDialog {
        id: destructiveDialog
        property string name
        property var action
        title: KI18n.i18n("Delete %1?", name)
        subtitle: KI18n.i18n("Are you sure you want to delete %1. You CAN NOT undo actions here.", name)
        onAccepted: action()
        standardButtons: Kirigami.Dialog.Yes | Kirigami.Dialog.Cancel
    }

    header: Kirigami.AbstractApplicationHeader {
        id: variantsHeader

        preferredHeight: headerLayout.implicitHeight + topPadding + bottomPadding

        topPadding: Kirigami.Units.smallSpacing
        bottomPadding: Kirigami.Units.smallSpacing

        RowLayout {
            id: headerLayout
            anchors.fill: parent

            Kirigami.Heading {
                text: KI18n.i18n("Layouts")
            }
            Kirigami.Badge {
                id: duplicateIndicator
                property var duplicates: []
                icon.source: "dialog-warning"
                visible: duplicates.length != 0
                background: Item {}
                Controls.ToolTip.text: KI18n.i18n("Duplicate layouts: %1\nMultiple layouts with the same name will overwrite each other.", duplicates.join(", "))
                Connections {
                    target: page.layoutList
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
                    const model = page.layoutList;
                    const seen = new Set();
                    const dupes = new Set();

                    for (let i = 0; i < model.rowCount(); i++) {
                        const name = model.value(i).name;
                        if (seen.has(name)) {
                            dupes.add(name);
                        }
                        seen.add(name);
                    }

                    duplicates = Array.from(dupes);
                }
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
            required property string name
            required property string description
            // required property var variant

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

                    Kirigami.TitleSubtitle {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        title: listItemRoot.name
                        subtitle: listItemRoot.description
                        color: duplicateIndicator.duplicates.includes(title) ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor
                        selected: listItem.highlighted || listItem.down
                        font: listItem.font
                    }
                    Controls.Button {
                        visible: listItem.hovered
                        icon.name: "edit-delete-remove"
                        text: KI18n.i18n("Delete")
                        Controls.ToolTip.text: text
                        Controls.ToolTip.visible: hovered
                        Controls.ToolTip.delay: Kirigami.Units.toolTipDelay

                        onClicked: page.destructive(listItemRoot.name, () => page.layoutList.remove(listItemRoot.index))
                        icon.height: Kirigami.Units.iconSizes.small
                        display: Controls.AbstractButton.IconOnly
                    }
                }
            }
        }
    }
    ListView {
        id: mainList
        model: page.layoutList
        delegate: delegateComponent
        clip: true
        topMargin: Kirigami.Units.smallSpacing
        currentIndex: page.layoutList.currentIndex
        onCurrentIndexChanged: {
            page.layoutList.currentIndex = currentIndex;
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
            placeholderText: KI18n.i18n("Layout name")
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            rightActions: Kirigami.Action {
                icon.name: "document-send"
                text: KI18n.i18n("Add layout")
                tooltip: text
                onTriggered: field.addEntry()
            }
            onAccepted: {
                addEntry();
                focus = false;
            }
            function addEntry() {
                if (field.text) {
                    page.layoutList.add(field.text);
                    field.text = "";
                }
            }
        }
    }
}
