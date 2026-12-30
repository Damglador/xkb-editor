import QtQuick
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Controls.MenuBar {
    Controls.Menu {
        title: KI18n.i18n("Edit")
        Kirigami.Action {
            text: undoStack.undoText ? KI18n.i18n("Undo") + ": " + undoStack.undoText : KI18n.i18n("Undo")
            icon.name: "edit-undo"
            enabled: undoStack.canUndo
            onTriggered: undoStack.undo()
            shortcut: StandardKey.Undo
        }
        Kirigami.Action {
            text: undoStack.redoText ? KI18n.i18n("Redo") + ": " + undoStack.redoText : KI18n.i18n("Redo")
            icon.name: "edit-redo"
            enabled: undoStack.canRedo
            onTriggered: undoStack.redo()
            shortcut: StandardKey.Redo
        }
    }
    Controls.Menu {
        title: KI18n.i18n("View")
        Kirigami.Action {
            text: KI18n.i18n("Variants sidebar")
            icon.source: "view-left-close"
            checkable: true
            checked: ViewSettings.variantsSidebar
            onToggled: ViewSettings.variantsSidebar = checked
        }
    }
    Controls.Menu {
        title: KI18n.i18n("Help")
        Kirigami.Action {
            text: KI18n.i18n("About")
            icon.name: "help-about"
            onTriggered: about.show()
        }
    }
}
