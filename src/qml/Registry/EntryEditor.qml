pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

import xkbeditor

Kirigami.ScrollablePage {
    id: page
    property var layout: Bridge.registry.layoutList.currentItem

    Kirigami.PlaceholderMessage {
        visible: !page.layout
        anchors.centerIn: parent
        text: i18n("No layout entry to edit")
        explanation: i18n("Open a file or add a layout in the sidebar.")
    }

    Loader {
        active: page.layout
        sourceComponent: layoutForm
    }

    Component {
        id: layoutForm
        ColumnLayout {
            visible: page.layout
            ConfigItemForm {
                configItem: page.layout
            }
            RowLayout {
                Controls.Label {
                    text: "Variant List"
                }
                Kirigami.Separator {
                    Layout.fillWidth: true
                    Kirigami.FormData.isSection: true
                }
            }

            Controls.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Kirigami.StyleHints.showFramedBackground: true
                clip: true
                Layout.minimumHeight: Kirigami.Units.gridUnit * 8
                contentItem: ListView {
                    id: variantsList
                    model: ListModel {
                        ListElement {
                            name: "sus"
                            description: "amongus"
                        }
                    }
                    delegate: Controls.ItemDelegate {
                        id: listItemRoot
                        required property var name
                        required property var description
                        width: variantsList.width - variantsList.leftMargin - variantsList.rightMargin
                        contentItem: RowLayout {
                            Kirigami.TitleSubtitle {
                                title: listItemRoot.name
                                subtitle: listItemRoot.description
                                Layout.fillWidth: true
                            }
                            Controls.Button {
                                icon.source: "document-edit"
                            }
                        }
                    }
                }
            }
        }
    }
}
