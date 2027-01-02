import QtQuick.Layouts
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami

Controls.Menu {
    id: menu
    required property var addElement
    property string tooltip
    property string placeholderText
    y: parent.height
    x: -width / 2 + parent.width / 2
    width: Kirigami.Units.gridUnit * 8
    onVisibleChanged: {
        if (visible) {
            textField.forceActiveFocus();
        }
    }
    Kirigami.ActionTextField {
        id: textField
        placeholderText: menu.placeholderText
        Controls.ToolTip.text: placeholderText
        Controls.ToolTip.visible: hovered
        onAccepted: menu.action()
        rightActions: Kirigami.Action {
            icon.name: "document-send"
            onTriggered: menu.action()
            tooltip: menu.tooltip
        }
    }
    function action() {
        if (textField.text) {
            menu.addElement(textField.text);
            menu.close();
            textField.text = "";
        }
    }
}
