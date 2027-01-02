import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami

import xkbeditor
import org.kde.ki18n

Kirigami.Page {
    id: root
    property var variant

    ColumnLayout {
        id: layout
        width: keyboard.width
        anchors.centerIn: parent

        RowLayout {
            Layout.fillWidth: true
            Controls.Label {
                text: KI18n.i18n("Flags:")
            }
            FlagsChips {
                Layout.fillWidth: true
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Controls.Label {
                text: KI18n.i18n("Includes:")
            }
            IncludesChips {
                enabled: !preview.checked
                Layout.fillWidth: true
            }
        }
        RowLayout {
            Controls.Label {
                text: KI18n.i18n("Variant:")
            }
            Controls.ComboBox {
                id: variantComboBox
                model: Bridge.file.variants
                textRole: "id"
                onActivated: Bridge.file.variantIndex = currentIndex
                enabled: count != 0
                Connections {
                    target: Bridge.file
                    function onVariantChanged() {
                        variantComboBox.currentIndex = Bridge.file.variantIndex;
                    }
                }
            }
            Controls.Label {
                text: KI18n.i18n("Name:")
            }
            Controls.TextField {
                enabled: root.variant
                text: root.variant ? root.variant.name : ""
                onTextEdited: undoStack.editText(root.variant, "name", text)

                Layout.fillWidth: true
                onAccepted: focus = false
            }
            Controls.ToolButton {
                id: preview
                text: KI18n.i18n("Preview")
                enabled: root.variant
                icon.name: "preview"
                checkable: true
                onEnabledChanged: if (!enabled)
                    checked = false
            }
        }

        Loader {
            id: keyboard
            sourceComponent: preview.checked ? previewComponent : keyboardComponent
        }
        Component {
            id: keyboardComponent
            Keyboard_ANSI {
                id: keyboard

                delegate: Key {
                    required property var modelData
                    keycode: modelData.keycode || keycode
                    label: modelData.label || label
                    legend: modelData.legend || legend
                    unitWidth: modelData.unitWidth || unitWidth
                    unitHeight: modelData.unitHeight || unitHeight
                }

                Controls.Popup {
                    anchors.centerIn: parent
                    background: Item {}
                    visible: !root.variant
                    closePolicy: Controls.Popup.NoAutoClose
                    Kirigami.PlaceholderMessage {
                        text: KI18n.i18n("No variant to edit")
                        explanation: KI18n.i18n("Open a file or add a variant in the sidebar.")
                    }
                }
            }
        }

        Component {
            id: previewComponent
            PreviewKeyboard {
                variant: root.variant
            }
        }

        Item {
            Layout.topMargin: -parent.spacing
            implicitWidth: keyboard.width
            implicitHeight: levelSelector.height

            Controls.Label {
                parent: levelSelector
                text: KI18n.i18n("Level:")
                padding: Kirigami.Units.smallSpacing
                anchors.right: parent.left
            }
            Controls.TabBar {
                id: levelSelector

                anchors.horizontalCenter: parent.horizontalCenter
                position: Controls.TabBar.Footer

                Repeater {
                    model: [KI18n.i18n("Default"), KI18n.i18n("Shift"), KI18n.i18n("L3M"), KI18n.i18n("L3M + Shift")]
                    delegate: Controls.TabButton {
                        required property var modelData
                        required property var index
                        text: index + 1
                        Controls.ToolTip.text: modelData
                        Controls.ToolTip.visible: hovered
                    }
                }
            }
        }

        Component {
            id: modifierBadgeComponent
            Kirigami.Badge {
                required property var modelData
                text: modelData.text
                implicitHeight: Kirigami.Units.gridUnit * 1.4
                icon.name: modelData.isGlobal ? "globe" : ""
                Controls.ToolTip.text: modelData.isGlobal ? "Set by desktop" : ""
                Controls.ToolTip.visible: modelData.isGlobal && hovered
            }
        }

        // GridLayout {
        //     uniformCellWidths: true
        //     columnSpacing: Kirigami.Units.largeSpacing
        //     Flow {
        //         Layout.preferredWidth: 1
        //         Layout.column: 0
        //         Layout.fillWidth: true
        //         spacing: Kirigami.Units.mediumSpacing
        //         Controls.Label {
        //             text: "L3M:"
        //             topPadding: Kirigami.Units.smallSpacing
        //             Controls.ToolTip.text: KI18n.i18n("Level 3 modifiers")
        //             Controls.ToolTip.visible: hh3.hovered
        //             HoverHandler {
        //                 id: hh3
        //             }
        //         }
        //         Repeater {
        //             model: root.variant.level3Mods
        //             delegate: modifierBadgeComponent
        //         }
        //         Item {
        //             Layout.fillWidth: true
        //         }
        //     }
        //
        //     Flow {
        //         // visible: false
        //         Layout.preferredWidth: 1
        //         Layout.column: 1
        //         Layout.fillWidth: true
        //         spacing: Kirigami.Units.mediumSpacing
        //         Controls.Label {
        //             text: KI18n.i18n("L5M:")
        //             topPadding: Kirigami.Units.smallSpacing
        //             Controls.ToolTip.text: KI18n.i18n("Level 5 modifiers")
        //             Controls.ToolTip.visible: hh5.hovered
        //             HoverHandler {
        //                 id: hh5
        //             }
        //         }
        //         Repeater {
        //             model: root.variant.level5Mods
        //             delegate: modifierBadgeComponent
        //         }
        //         Item {
        //             Layout.fillWidth: true
        //         }
        //     }
        // }
    }
}
