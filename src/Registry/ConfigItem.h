#pragma once

#include <QObject>
#include <QString>
#include <QStringList>
#include <QtXml/qdom.h>

#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class ConfigItem : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(QString description READ description WRITE setDescription NOTIFY descriptionChanged)
    Q_PROPERTY(QString shortDescription READ shortDescription WRITE setShortDescription NOTIFY
                   shortDescriptionChanged)
    Q_PROPERTY(QStringList countryList READ countryList NOTIFY countryListChanged)
    Q_PROPERTY(QStringList languageList READ languageList NOTIFY languageListChanged)
public:
    QDomElement m_element;
    QDomElement m_configItemElement;
    bool isNull() { return m_element.isNull(); }
    ConfigItem() {}
    ConfigItem(QDomElement& parentElement, QObject* parent = nullptr) : QObject(parent) {
        m_element = parentElement;
        m_configItemElement = m_element.firstChildElement(u"configItem"_s);
        if (m_configItemElement.isNull()) {
            m_configItemElement = m_element.ownerDocument().createElement(u"configItem"_s);
            m_element.appendChild(m_configItemElement);
        }
    }

    QString name() { return m_configItemElement.firstChildElement(u"name"_s).text(); }
    void setName(QString value) {
        if (value != name()) {
            QDomDocument doc = m_configItemElement.ownerDocument();
            QDomElement element = m_configItemElement.firstChildElement(u"name"_s);
            QDomElement newElement = doc.createElement(u"name"_s);
            QDomText newText = doc.createTextNode(value);
            newElement.appendChild(newText);
            if (!element.isNull()) {
                m_configItemElement.replaceChild(newElement, element);
            } else {
                m_configItemElement.appendChild(newElement);
            }
            Q_EMIT nameChanged();
        }
    }

    QString description() { return m_configItemElement.firstChildElement(u"description"_s).text(); }
    void setDescription(QString value) {
        if (value != description()) {
            QDomDocument doc = m_configItemElement.ownerDocument();
            QDomElement element = m_configItemElement.firstChildElement(u"description"_s);
            QDomElement newElement = doc.createElement(u"description"_s);
            QDomText newText = doc.createTextNode(value);
            newElement.appendChild(newText);
            if (!element.isNull()) {
                m_configItemElement.replaceChild(newElement, element);
            } else {
                m_configItemElement.appendChild(newElement);
            }
            Q_EMIT descriptionChanged();
        }
    }

    QString shortDescription() {
        return m_configItemElement.firstChildElement(u"shortDescription"_s).text();
    }
    void setShortDescription(QString value) {
        if (value != description()) {
            QDomDocument doc = m_configItemElement.ownerDocument();
            QDomElement element = m_configItemElement.firstChildElement(u"shortDescription"_s);
            QDomElement newElement = doc.createElement(u"shortDescription"_s);
            QDomText newText = doc.createTextNode(value);
            newElement.appendChild(newText);
            if (!element.isNull()) {
                m_configItemElement.replaceChild(newElement, element);
            } else {
                m_configItemElement.appendChild(newElement);
            }
            Q_EMIT shortDescriptionChanged();
        }
    }

    QStringList countryList() {
        QStringList list;
        QDomElement listElement = m_configItemElement.firstChildElement(u"countryList"_s);
        ForEveryChild(listElement, COUNTRY_TAG) { list.append(e.text()); }
        return list;
    }

    Q_INVOKABLE bool addCountry(QString country) {
        if (countryList().contains(country)) {
            return false;
        }
        if (addElement(m_configItemElement, country, u"countryList"_s, COUNTRY_TAG)) {
            Q_EMIT countryListChanged();
            return true;
        }
        return false;
    }

    Q_INVOKABLE bool removeCountry(QString country) {
        if (removeElement(m_configItemElement, country, u"countryList"_s, COUNTRY_TAG)) {
            Q_EMIT countryListChanged();
            return true;
        }
        return false;
    }

    QStringList languageList() {
        QStringList list;
        QDomElement listElement = m_configItemElement.firstChildElement(u"languageList"_s);
        ForEveryChild(listElement, LANGUAGE_TAG) { list.append(e.text()); }
        return list;
    }

    Q_INVOKABLE bool addLanguage(QString lang) {
        if (countryList().contains(lang)) {
            return false;
        }
        if (addElement(m_configItemElement, lang, u"languageList"_s, LANGUAGE_TAG)) {
            Q_EMIT languageListChanged();
            return true;
        }
        return false;
    }

    Q_INVOKABLE bool removeLanguage(QString lang) {
        if (removeElement(m_configItemElement, lang, u"languageList"_s, LANGUAGE_TAG)) {
            Q_EMIT languageListChanged();
            return true;
        }
        return false;
    }
Q_SIGNALS:
    void nameChanged();
    void descriptionChanged();
    void shortDescriptionChanged();
    void countryListChanged();
    void languageListChanged();

    // General functions
protected:
    static bool removeElement(QDomElement element, QString text, QString listTag, QString itemTag) {
        QDomElement listElement = element.firstChildElement(listTag);
        if (listElement.isNull()) {
            return false;
        }
        ForEveryChild(listElement, itemTag) {
            if (e.text() == text) {
                listElement.removeChild(e);
                if (!listElement.hasChildNodes()) {
                    element.removeChild(listElement);
                }
                return true;
            }
        }
        return false;
    }

    static bool addElement(QDomElement element, QString text, QString listTag, QString itemTag) {
        QDomDocument doc = element.ownerDocument();
        QDomElement listElement = element.firstChildElement(listTag);
        if (listElement.isNull()) {
            listElement = doc.createElement(listTag);
            element.appendChild(listElement);
        }
        // https://stackoverflow.com/questions/6753782/edit-value-of-a-qdomelement
        QDomElement newElement = doc.createElement(itemTag);
        QDomText newText = doc.createTextNode(text);
        newElement.appendChild(newText);
        listElement.appendChild(newElement);
        return true;
    }
};
} // namespace XkbRegistry
