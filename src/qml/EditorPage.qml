import QtCore
import QtQuick
import QtQuick.Dialogs
import QtQuick.Controls as Controls
import Qt.labs.platform as Platform

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Kirigami.Page {
    id: page
    title: KI18n.i18n("Layout editor")
    required property var file
    // globalToolBarStyle: Kirigami.ApplicationHeaderStyle.None
    padding: 0
    actions: [
        Kirigami.Action {
            text: KI18n.i18n("File")
            icon.source: "text-plain"

            Kirigami.Action {
                text: KI18n.i18n("New")
                displayHint: Kirigami.DisplayHint.IconOnly
                icon.name: "document-new"
                onTriggered: window.destructive(() => Bridge.file.clear())
            }
            Kirigami.Action {
                text: KI18n.i18n("Open...")
                displayHint: Kirigami.DisplayHint.IconOnly
                icon.name: "document-open"
                onTriggered: window.destructive(() => openDialog.open())
                shortcut: StandardKey.Open
            }
            Kirigami.Action {
                text: KI18n.i18n("Save")
                displayHint: Kirigami.DisplayHint.IconOnly
                icon.name: "document-save"
                onTriggered: {
                    if (Bridge.file.path) {
                        window.save();
                    } else {
                        saveDialog.open();
                    }
                }
                shortcut: StandardKey.Save
            }
            Kirigami.Action {
                text: KI18n.i18n("Save As...")
                displayHint: Kirigami.DisplayHint.IconOnly
                icon.name: "document-save-as"
                onTriggered: saveDialog.open()
                shortcut: StandardKey.SaveAs
            }
            Kirigami.Action {
                separator: true
            }
            Kirigami.Action {
                text: KI18n.i18n("Open in a text editor")
                icon.source: "text-plain"
                onTriggered: Qt.openUrlExternally("file://" + Bridge.file.path)
            }
            Kirigami.Action {
                text: KI18n.i18n("Open source directory")
                icon.source: "directory"
                onTriggered: Qt.openUrlExternally("file://" + Bridge.file.path.substring(0, Bridge.file.path.lastIndexOf('/')))
            }
        },
        Kirigami.Action {
            text: KI18n.i18n("Preview output file")
            icon.source: "format-text-code"
            onTriggered: previewDialog.open()
        },
        Kirigami.Action {
            text: KI18n.i18n("Import variants...")
            icon.source: "document-import"
            onTriggered: importFileDialog.open()
        },
        Kirigami.Action {
            separator: true
        },
        Kirigami.Action {
            text: KI18n.i18n("Show legends")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            icon.source: "input-keyboard"
            checkable: true
            checked: ViewSettings.showLegends
            onToggled: ViewSettings.showLegends = checked
        },
        Kirigami.Action {
            text: KI18n.i18n("Show fallback characters")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            icon.source: "character-set"
            checkable: true
            checked: ViewSettings.showFallbacks
            onToggled: ViewSettings.showFallbacks = checked
        },
        Kirigami.Action {
            separator: true
            displayHint: Kirigami.DisplayHint.AlwaysHide
        },
        Kirigami.Action {
            text: KI18n.i18n("Unicode table")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            icon.name: "open-link-symbolic"
            onTriggered: Qt.openUrlExternally("https://symbl.cc/en/unicode-table/")
        },
        Kirigami.Action {
            text: KI18n.i18n("Xkb documentation")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            icon.name: "open-link-symbolic"
            onTriggered: Qt.openUrlExternally("https://xkbcommon.org/doc/current/keymap-text-format-v1-v2.html#the-xkb_symbols-section")
        },
        Kirigami.Action {
            text: KI18n.i18n("Keysym table")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            icon.name: "table"
            onTriggered: keysymTable.show()
        }
    ]

    // ==== DIALOGS FOR ACTIONS
    FilePreview {
        id: previewDialog
        file: Bridge.file
    }
    KeysymTable {
        id: keysymTable
        visible: false
    }
    Platform.FileDialog {
        id: openDialog
        title: KI18n.i18n("Open xkb layout")
        fileMode: FileDialog.OpenFile

        onAccepted: Bridge.file.load(file)
        folder: StandardPaths.standardLocations(StandardPaths.ConfigLocation)[0] + "/xkb/symbols"
    }
    Platform.FileDialog {
        id: saveDialog
        title: KI18n.i18n("Save xkb layout")
        fileMode: FileDialog.SaveFile

        onAccepted: {
            let result = Bridge.file.write(file);
            if (result) {
                undoStack.setClean();
                Bridge.file.path = file;
            }
        }
        folder: StandardPaths.standardLocations(StandardPaths.ConfigLocation)[0] + "/xkb/symbols"
    }
    Platform.FileDialog {
        id: importFileDialog
        title: KI18n.i18n("Import variants from xkb layout")
        fileMode: FileDialog.OpenFile

        onAccepted: importDialogLoader.load(file)
        folder: "file:///usr/share/xkeyboard-config-2/symbols/"
    }
    Loader {
        id: importDialogLoader
        active: false
        sourceComponent: ImportDialog {
            y: parent ? Math.round(((parent && parent.height) - implicitHeight) / 2) + Kirigami.Units.gridUnit * 2 * (1 - opacity) : 0 // move animation
        }
        function load(filePath) {
            active = true;
            item.load(filePath);
        }
        Connections {
            target: importDialogLoader.item
            function onClosed() {
                importDialogLoader.active = false;
            }
        }
    }
    // ==== END OF DIALOGS FOR ACTIONS

    Controls.SplitView {
        anchors.fill: parent
        VariantsList {
            id: variantsList
            file: page.file

            visible: ViewSettings.variantsSidebar
            Controls.SplitView.preferredWidth: Kirigami.Units.gridUnit * 12
            Controls.SplitView.maximumWidth: page.width / 2
            Controls.SplitView.minimumWidth: Kirigami.Units.gridUnit * 7
            z: editorView.z + 1
        }
        VariantEditor {
            id: editorView
            variant: page.file.variant
        }
        handle: Kirigami.Separator {}
        Component.onCompleted: restoreState(settings.splitView)
        Component.onDestruction: settings.splitView = saveState()
    }

    Settings {
        id: settings
        category: "Editor"
        location: Paths.stateFile
        property var splitView
    }
}
