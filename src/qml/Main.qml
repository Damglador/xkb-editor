pragma ComponentBehavior: Bound

import QtCore
import QtCore as QtCore
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.ki18n

import xkbeditor

Kirigami.ApplicationWindow {
    id: window

    title: Bridge.file.path ?? Application.displayName

    minimumWidth: Kirigami.Units.gridUnit * 46
    minimumHeight: Kirigami.Units.gridUnit * 22
    width: Kirigami.Units.gridUnit * 60
    height: Kirigami.Units.gridUnit * 22

    QtCore.Settings {
        category: "Window"
        location: Paths.stateFile
        property alias width: window.width
        property alias height: window.height
    }

    pageStack.initialPage: editorPage

    menuBar: MenuBar {}

    EditorPage {
        id: editorPage
        Component.onCompleted: Bridge.loadTestVariant()
        file: Bridge.file
    }

    UndoStack {
        id: undoStack
    }

    }

    Connections {
        target: Bridge
        function onError(str) {
            statusBarLabel.setError(str);
        }
        function onNotify(str) {
            showPassiveNotification(str);
        }
        function onFileChanged() {
            undoStack.clear();
        }
    }

    Kirigami.AbstractCard {
        id: statusBar

        visible: false

        parent: window.overlay
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        padding: Kirigami.Units.smallSpacing

        Timer {
            id: timeout

            interval: 5000
            running: true
            repeat: false
            onTriggered: statusBar.visible = false
        }
        onVisibleChanged: if (visible == true)
            timeout.start()

        contentItem: RowLayout {
            HoverHandler {
                onHoveredChanged: if (hovered)
                    timeout.stop()
                else
                    timeout.start()
            }
            Kirigami.SelectableLabel {
                id: statusBarLabel

                function setStatus(str) {
                    text = str;
                    statusBar.visible = true;
                    color = Kirigami.Theme.textColor;
                }
                function setError(str) {
                    setStatus(KI18n.i18n("Error:") + " " + str);
                    color = Kirigami.Theme.negativeTextColor;
                }
                function setWarning(str) {
                    setStatus(KI18n.i18n("Warning:") + " " + str);
                    color = Kirigami.Theme.neutralBackgroundColor;
                }
            }
        }
    }

    About {
        id: about
        visible: false
    }

    property bool closing: false
    onClosing: close => {
        close.accepted = closing;
        destructive(() => {
            closing = true;
            window.close();
        });
    }
    function save() {
        if (Bridge.file.path) {
            let result = Bridge.file.write(Bridge.file.path);
            if (result) {
                undoStack.setClean();
            }
            return result;
        }
        Bridge.error(KI18n.i18n("Please use «Save As...»"));
        return false;
    }
    function destructive(callback) {
        if (undoStack.isClean())
            callback();
        else
            unsavedDialog.prompt(callback);
    }
    Kirigami.PromptDialog {
        id: unsavedDialog
        property var postAction
        modal: true
        iconName: "dialog-warning"
        title: KI18n.i18n("Unsaved changes")
        subtitle: KI18n.i18n("Do you want to save them?")
        standardButtons: Kirigami.Dialog.Save | Kirigami.Dialog.Discard
        onAccepted: {
            close();
            if (window.save())
                postAction();
        }
        onDiscarded: {
            close();
            postAction();
        }
        function prompt(callback) {
            postAction = callback;
            open();
        }
    }
}
