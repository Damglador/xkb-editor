#pragma once

#include <QAbstractListModel>
#include <QFile>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QXmlStreamReader>
#include <QtXml/qdom.h>
#include <qnamespace.h>
#include <qobject.h>
#include <qtmetamacros.h>

#include "LayoutList.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class RegistryFile : public QObject {
    Q_OBJECT
    QDomDocument m_doc;
    LayoutList m_layoutList;
    Q_PROPERTY(LayoutList* layoutList READ layoutList CONSTANT)

public:
    RegistryFile(QObject* parent = nullptr) : QObject(parent) {}

    void load(const QString& filePath) {
        QFile file(filePath);
        if (!file.open(QFile::ReadOnly)) {
            return;
        }
        if (!m_doc.setContent(&file)) {
            m_doc = QDomDocument(u"xkbConfigRegistry"_s);
        }
        file.close();
        QDomElement docElement = m_doc.documentElement();
        if (docElement.isNull()) {
            docElement = m_doc.createElement(u"xkbConfigRegistry"_s);
            m_doc.appendChild(docElement);
        }
        QDomElement layoutListElement = docElement.firstChildElement(u"layoutList"_s);
        if (layoutListElement.isNull()) {
            layoutListElement = m_doc.createElement(u"layoutList"_s);
            docElement.appendChild(layoutListElement);
        }
        m_layoutList.load(layoutListElement);
    }

    LayoutList* layoutList() { return &m_layoutList; }
};

} // namespace XkbRegistry
