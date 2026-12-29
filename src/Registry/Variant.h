#pragma once

#include <QtXml/qdom.h>

#include "ConfigItem.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {
class Variant : public ConfigItem {
public:
    Variant(QDomElement& variantElement, QObject* parent = nullptr)
        : ConfigItem(variantElement, parent) {};

    static Variant* appendTo(QDomElement& variantListElement, const QString& name,
                             QObject* parent = nullptr) {
        QDomDocument doc = variantListElement.ownerDocument();
        QDomElement variantElement = doc.createElement(u"variant"_s);
        variantListElement.appendChild(variantElement);
        QDomElement configItemElement = doc.createElement(u"configItem"_s);
        variantElement.appendChild(configItemElement);
        QDomElement nameElement = doc.createElement(u"name"_s);
        configItemElement.appendChild(nameElement);
        QDomText nameText = doc.createTextNode(name);
        nameElement.appendChild(nameText);
        return new Variant(variantElement, parent);
    }
};
} // namespace XkbRegistry
