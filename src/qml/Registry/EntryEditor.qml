pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Kirigami.ScrollablePage {
    id: page
    property var layout: Bridge.registry.layoutList.currentItem

    function editVariant(variant) {
        variantDialog.variant = variant;
        variantDialog.open();
    }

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

    Kirigami.PlaceholderMessage {
        visible: !page.layout
        anchors.centerIn: parent
        text: KI18n.i18n("No layout entry to edit")
        explanation: KI18n.i18n("Open a file or add a layout in the sidebar.")
    }

    Kirigami.Dialog {
        id: variantDialog
        property var variant
        title: KI18n.i18n("Editing variant «%1»", variant ? variant.name : "N/A")
        contentItem: ConfigItemForm {
            configItem: variantDialog.variant
            nameInfo: KI18n.i18n("ID of the variant in the layout's symbols file. Required.")
            descriptionInfo: KI18n.i18n("Human-readable variant name.")
            shortDescriptionInfo: KI18n.i18n("Usually an ISO 639 Set 1 language code.")
        }
        padding: Kirigami.Units.largeSpacing
        customFooterActions: [
            Kirigami.Action {
                text: KI18n.i18n("Delete")
                icon.source: "edit-delete"
                onTriggered: page.destructive(variantDialog.variant.name, () => {
                    page.layout.variantList.remove(variantDialog.variant);
                    variantDialog.close();
                })
            }
        ]
    }

    RowLayout {
        visible: page.layout
        ConfigItemForm {
            id: form
            configItem: page.layout
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            nameInfo: KI18n.i18n("Name of the corresponding symbols file. Required.")
            descriptionInfo: KI18n.i18n("Human-readable layout name.")
            shortDescriptionInfo: KI18n.i18n("Usually an ISO 639 Set 1 language code.")
        }
        Kirigami.Card {
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            padding: 0
            header: ColumnLayout {
                Kirigami.Heading {
                    topPadding: Kirigami.Units.largeSpacing
                    leftPadding: Kirigami.Units.largeSpacing
                    text: KI18n.i18n("Variant List")
                }
                Kirigami.Separator {
                    Layout.fillWidth: true
                }
            }
            contentItem: ColumnLayout {
                spacing: 0
                Repeater {
                    id: variantsList
                    model: page.layout.variantList
                    delegate: Controls.ItemDelegate {
                        id: listItemRoot
                        required property var index
                        required property var variant
                        // FOR SOME FUCKING REASON THEY'RE NOT EQUAL BY DEFAULT
                        // WHAT THE FUCK KDE
                        topPadding: bottomPadding
                        Layout.fillWidth: true
                        contentItem: RowLayout {
                            Kirigami.TitleSubtitle {
                                title: listItemRoot.variant.name
                                subtitle: listItemRoot.variant.description
                                Layout.fillWidth: true
                            }
                            Controls.Button {
                                // visible: listItemRoot.hovered
                                icon.source: "document-edit"
                                onClicked: page.editVariant(listItemRoot.variant)
                            }
                        }
                    }
                }
                Kirigami.PlaceholderMessage {
                    Layout.minimumHeight: Kirigami.Units.gridUnit * 2.25
                    visible: variantsList.count == 0
                    text: KI18n.i18n("Nothing here")
                }
                Item {
                    Layout.fillHeight: true
                }
            }
            footer: ColumnLayout {
                Kirigami.Separator {
                    Layout.fillWidth: true
                }
                Kirigami.ActionTextField {
                    id: field
                    placeholderText: KI18n.i18n("Variant name")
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
                            page.layout.variantList.add(field.text);
                            field.text = "";
                        }
                    }
                }
            }
        }
    }
}
