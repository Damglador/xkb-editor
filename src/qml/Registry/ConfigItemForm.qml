pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: form
    required property var configItem
    RowLayout {
        Kirigami.FormData.label: i18n("Name")
        Controls.TextField {
            text: form.configItem.name
        }
        Kirigami.ContextualHelpButton {
            toolTipText: i18n("Name of the coresponding symbols file.")
        }
    }
    RowLayout {
        Kirigami.FormData.label: i18n("Description")
        Controls.TextField {
            text: form.configItem.description
        }
        Kirigami.ContextualHelpButton {
            toolTipText: i18n("Human-readable layout name.")
        }
    }
    RowLayout {
        Kirigami.FormData.label: i18n("Short Description")
        Controls.TextField {
            text: form.configItem.shortDescription
        }
        Kirigami.ContextualHelpButton {
            toolTipText: i18n("ISO 639 Set 1 language code. Click for more info.")
            onClicked: Qt.openUrlExternally("https://en.wikipedia.org/wiki/List_of_ISO_639_language_codes")
        }
    }
    Flow {
        Kirigami.FormData.label: i18n("Country List")
        clip: true
        Layout.fillWidth: true
        Layout.fillHeight: true

        Kirigami.StyleHints.showFramedBackground: true
        Repeater {
            model: form.configItem.countryList
            delegate: Kirigami.Chip {
                required property var modelData
                text: modelData
                onRemoved: form.configItem.removeCountry(modelData)
            }
        }
    }
    Flow {
        Kirigami.FormData.label: i18n("Language List")
        clip: true
        Layout.fillWidth: true
        Layout.fillHeight: true

        Kirigami.StyleHints.showFramedBackground: true
        Repeater {
            model: form.configItem.languageList
            delegate: Kirigami.Chip {
                required property var modelData
                text: modelData
                onRemoved: form.configItem.removeLanguage(modelData)
            }
        }
    }
}
