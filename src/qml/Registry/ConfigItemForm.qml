pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.ki18n

Kirigami.FormLayout {
    id: form
    required property var configItem
    property string nameInfo
    property string descriptionInfo
    property string shortDescriptionInfo
    RowLayout {
        Kirigami.FormData.label: KI18n.i18n("Name")
        Controls.TextField {
            text: form.configItem ? form.configItem.name : ""
            onTextEdited: form.configItem.name = text
        }
        Kirigami.ContextualHelpButton {
            visible: form.nameInfo
            toolTipText: form.nameInfo
        }
    }
    RowLayout {
        Kirigami.FormData.label: KI18n.i18n("Description")
        Controls.TextField {
            text: form.configItem ? form.configItem.description : ""
            onTextEdited: form.configItem.description = text
        }
        Kirigami.ContextualHelpButton {
            visible: form.descriptionInfo
            toolTipText: form.descriptionInfo
        }
    }
    RowLayout {
        Kirigami.FormData.label: KI18n.i18n("Short Description")
        Controls.TextField {
            text: form.configItem ? form.configItem.shortDescription : ""
            onTextEdited: form.configItem.shortDescription = text
        }
        Kirigami.ContextualHelpButton {
            visible: form.shortDescriptionInfo
            toolTipText: form.shortDescriptionInfo
        }
    }
    Flow {
        Kirigami.FormData.label: KI18n.i18n("Country List")
        clip: true
        Layout.fillWidth: true
        Layout.fillHeight: true

        Kirigami.StyleHints.showFramedBackground: true
        Repeater {
            model: form.configItem ? form.configItem.countryList : []
            delegate: Kirigami.Chip {
                required property var modelData
                text: modelData
                onRemoved: form.configItem.removeCountry(modelData)
            }
        }
    }
    Flow {
        Kirigami.FormData.label: KI18n.i18n("Language List")
        clip: true
        Layout.fillWidth: true
        Layout.fillHeight: true

        Kirigami.StyleHints.showFramedBackground: true
        Repeater {
            model: form.configItem ? form.configItem.languageList : []
            delegate: Kirigami.Chip {
                required property var modelData
                text: modelData
                onRemoved: form.configItem.removeLanguage(modelData)
            }
        }
    }
}
