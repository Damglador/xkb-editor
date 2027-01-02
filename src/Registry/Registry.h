#pragma once

#include <QDir>
#include <QDomDocument>
#include <QDomElement>
#include <QFile>
#include <QFileInfo>
#include <QObject>
#include <QString>
#include <QStringList>

#include "LayoutList.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class RegistryFile : public QObject {
    Q_OBJECT
    QString m_path;
    QDomDocument m_doc;
    LayoutList m_layoutList;
    Q_PROPERTY(QString path READ path WRITE setPath NOTIFY pathChanged)
    Q_PROPERTY(LayoutList* layoutList READ layoutList CONSTANT)

public:
    RegistryFile(QObject* parent = nullptr) : QObject(parent) {}

    QString path() const { return m_path; }

    void setPath(const QString& value) {
        if (m_path != value) {
            m_path = value;
            Q_EMIT pathChanged();
        }
    }

    Q_INVOKABLE void load(const QString& filePath) {
        QFile file(filePath);
        if (!file.open(QFile::ReadOnly | QFile::Text)) {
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
        setPath(filePath);
    }

    Q_INVOKABLE void write(const QString& filePath) {
        QFile file(filePath);
        QFileInfo fileInfo(file);
        if (fileInfo.dir().exists()) {
            QDir().mkpath(fileInfo.dir().path());
        }
        if (!file.open(QFile::WriteOnly | QFile::Text)) {
            return;
        }
        // https://runebook.dev/en/docs/qt/qdomnode/save
        QTextStream out(&file);
        m_doc.save(out, 4);
        file.close();
    }

    LayoutList* layoutList() { return &m_layoutList; }
Q_SIGNALS:
    void pathChanged();
};

} // namespace XkbRegistry
