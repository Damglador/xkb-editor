pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

import org.kde.kirigami as Kirigami

import xkbeditor

Kirigami.Dialog {
    id: previewDialog
    property SymbolsFile file
    preferredWidth: Kirigami.Units.gridUnit * 20


    Kirigami.SelectableLabel {
        id: textField
        wrapMode: TextEdit.NoWrap
        readOnly: true
        font: Kirigami.Theme.fixedWidthFont
    }
    onOpened: {
        textField.text = previewDialog.file.toXkb();
    }
}
