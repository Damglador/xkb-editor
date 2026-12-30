pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Kirigami.Dialog {
    id: importDialog
    property string fileName: (file.path.slice(file.path.lastIndexOf("/") + 1))
    property list<bool> selected: []
    title: KI18n.i18n("Import variants from %1", fileName)
    preferredWidth: Kirigami.Units.gridUnit * 20
    standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
    onAccepted: {
        for (let i = 0; i < file.variants.rowCount(); i++) {
            let variant = file.variants.get(i);
            if (selected[i] ?? false) {
                Bridge.noGC(variant);
                Bridge.file.variants.append(variant);
                Bridge.notify(KI18n.i18n("Imported %1", variant.id));
            }
        }
    }

    ListView {
        id: listView
        model: file.variants
        delegate: listItemDelegate
    }

    function load(filePath) {
        file.load(filePath);
    }

    SymbolsFile {
        id: file
    }

    Connections {
        target: file
        function onError(message) {
            Bridge.error(message);
        }
        function onFileLoaded() {
            importDialog.open();
        }
    }

    Component {
        id: listItemDelegate
        Controls.CheckDelegate {
            id: listItem
            required property var modelData
            required property var variant
            required property int index
            text: variant.id
            property string subtitle: variant.name
            width: listView.width - listView.leftMargin - listView.rightMargin
            checked: importDialog.selected[index] ?? false
            onClicked: importDialog.selected[index] = checked
            Controls.ToolTip {
                id: tooltip
                visible: listItem.hovered
                delay: Kirigami.Units.toolTipDelay * 1.4
                contentItem: Loader {
                    active: tooltip.visible
                    sourceComponent: PreviewKeyboard {
                        variant: listItem.variant
                        fillWidth: Kirigami.Units.gridUnit * 30
                    }
                }
            }
            contentItem: Kirigami.TitleSubtitle {
                title: listItem.text
                subtitle: listItem.subtitle
                selected: listItem.highlighted || listItem.down
                font: listItem.font
            }
        }
    }
}
