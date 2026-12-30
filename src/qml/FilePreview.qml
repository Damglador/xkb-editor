pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami

import xkbeditor

Kirigami.Dialog {
    id: previewDialog
    property SymbolsFile file
    property string text
    preferredWidth: Kirigami.Units.gridUnit * 20

    Loader {
        sourceComponent: previewDialog.text ? textComponent : placeholderComponenet
    }

    Component {
        id: placeholderComponenet
        Kirigami.LoadingPlaceholder {}
    }

    Component {
        id: textComponent
        Kirigami.SelectableLabel {
            id: textField
            text: previewDialog.text
            wrapMode: TextEdit.NoWrap
            readOnly: true
            font: Kirigami.Theme.fixedWidthFont
        }
    }

    onVisibleChanged: {
        if (visible) {
            previewDialog.text = previewDialog.file.toXkb();
        }
    }
    onClosed: {
        previewDialog.text = "";
    }
}
