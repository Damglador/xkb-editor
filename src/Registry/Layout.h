#pragma once

#include <QObject>
#include <QString>
#include <QStringList>
#include <QtXml/qdom.h>

#include "ConfigItem.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class Layout : public ConfigItem {
    Q_OBJECT
public:
    Layout() {}
    Layout(QDomElement& layoutElement, QObject* parent = nullptr)
        : ConfigItem(layoutElement, parent) {}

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
};
} // namespace XkbRegistry
