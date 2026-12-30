pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami
import org.kde.ki18n

Controls.Menu {
    id: menu
    required property int type
    property var include

    enum Type {
        Edit,
        Add
    }

    function action() {
        if (menu.type == IncludeMenu.Type.Add) {
            if (pathField.text) {
                undoStack.addInclude(root.variant.includes, pathField.text + "(" + variantField.text + ")");
                pathField.text = "";
                variantField.text = "";
                menu.close();
            }
        } else {
            if (menu.include) {
                undoStack.editText(menu.include, "path", pathField.text);
                undoStack.editText(menu.include, "variant", variantField.text);
                root.variant.reloadIncludes();
            }
        }
    }

    y: parent.height
    ColumnLayout {
        RowLayout {
            Controls.TextField {
                id: pathField
                placeholderText: KI18n.i18n("Path")
                implicitWidth: Kirigami.Units.gridUnit * 4
                text: menu.include ? menu.include.path : ""
                onAccepted: menu.action()
                onVisibleChanged: forceActiveFocus()
            }
            Controls.TextField {
                id: variantField
                placeholderText: KI18n.i18n("Variant")
                implicitWidth: Kirigami.Units.gridUnit * 4
                text: (menu.include && menu.include.variant) ? menu.include.variant : ""
                onAccepted: menu.action()
            }
        }
        Controls.Button {
            id: removeButton
            visible: menu.type == IncludeMenu.Type.Edit
            Layout.fillWidth: true
            icon.name: "dialog-ok"
            text: KI18n.i18n("Confirm")
            onClicked: menu.action()
        }
        Controls.Button {
            id: addButton
            visible: menu.type == IncludeMenu.Type.Add
            Layout.fillWidth: true
            icon.name: "add"
            text: KI18n.i18n("Add include")
            onClicked: menu.action()
        }
    }
}
