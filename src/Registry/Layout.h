#pragma once

#include <QDomDocument>
#include <QDomElement>
#include <QDomText>
#include <QObject>
#include <QString>

#include "ConfigItem.h"
#include "VariantList.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class Layout : public ConfigItem {
    Q_OBJECT

    VariantList m_variantList;
    Q_PROPERTY(VariantList* variantList READ variantList CONSTANT)
public:
    Layout() {}
    Layout(QDomElement& layoutElement, QObject* parent = nullptr)
        : ConfigItem(layoutElement, parent) {
        QDomElement variantListElement = layoutElement.firstChildElement(u"variantList"_s);
        if (variantListElement.isNull()) {
            QDomDocument doc = layoutElement.ownerDocument();
            variantListElement = doc.createElement(u"variantList"_s);
            layoutElement.appendChild(variantListElement);
        }
        m_variantList.load(variantListElement);
    }

    // Creates a layout/configItem/name(<name>) structure in <layoutListElement>
    // and returns the Layout object of it.
    static Layout* appendTo(QDomElement& layoutListElement, const QString& name,
                            QObject* parent = nullptr) {
        QDomDocument doc = layoutListElement.ownerDocument();
        QDomElement layoutElement = doc.createElement(u"layout"_s);
        layoutListElement.appendChild(layoutElement);
        QDomElement configItemElement = doc.createElement(u"configItem"_s);
        layoutElement.appendChild(configItemElement);
        QDomElement nameElement = doc.createElement(u"name"_s);
        configItemElement.appendChild(nameElement);
        QDomText nameText = doc.createTextNode(name);
        nameElement.appendChild(nameText);
        return new Layout(layoutElement, parent);
    }

    VariantList* variantList() { return &m_variantList; }
};
} // namespace XkbRegistry
