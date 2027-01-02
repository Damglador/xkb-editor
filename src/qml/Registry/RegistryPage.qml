import QtCore
import QtQuick
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Kirigami.Page {
    id: page
    title: KI18n.i18n("Registry editor")
    padding: 0

    actions: [
        Kirigami.Action {
            text: i18n("Reset")
            icon.source: "edit-undo"
            onTriggered: Bridge.registry.load(Bridge.registry.path)
        },
        Kirigami.Action {
            text: i18n("Save")
            icon.source: "document-save"
            onTriggered: Bridge.registry.write(Bridge.registry.path)
        }
    ]

    Controls.SplitView {
        anchors.fill: parent
        LayoutList {
            id: layoutList
            layoutList: Bridge.registry.layoutList

            visible: ViewSettings.variantsSidebar
            Controls.SplitView.preferredWidth: Kirigami.Units.gridUnit * 12
            Controls.SplitView.maximumWidth: page.width / 2
            // Controls.SplitView.minimumWidth: Kirigami.Units.gridUnit * 7
            // z: editorView.z + 1
        }
        EntryEditor {
            id: editorView
        }
        handle: Kirigami.Separator {}
        Component.onCompleted: restoreState(settings.splitView)
        Component.onDestruction: settings.splitView = saveState()
    }

    Settings {
        id: settings
        category: "RegistryEditor"
        location: Paths.stateFile
        property var splitView
    }
}
