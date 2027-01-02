#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QtLogging>
#include <QtQmlIntegration>

#include "KeysymTable.h"
#include "Registry/Registry.h"
#include "SymbolsFile.h"
#include "getchar.h"

using XkbRegistry::RegistryFile;

class Bridge : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_ELEMENT

    Q_PROPERTY(SymbolsFile* file READ file CONSTANT)
    Q_PROPERTY(RegistryFile* registry READ registry CONSTANT)
    Q_PROPERTY(KeysymTableModel* keysymTable READ keysymTable CONSTANT)

    SymbolsFile m_file = SymbolsFile(this);
    RegistryFile m_registry = RegistryFile(this);
    KeysymTableModel* m_keysymTable = new KeysymTableModel(this);

public:
    Bridge(QObject* parent = nullptr) : QObject(parent) {
        connect(this, &Bridge::error, this, &Bridge::print);
        connect(&m_file, &SymbolsFile::error, this, &Bridge::error);
        connect(&m_file, &SymbolsFile::fileLoaded, this, &Bridge::fileChanged);
        QString registryPath = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) +
                        u"/xkb/rules/evdev.xml"_s;
        m_registry.load(registryPath);
    }
    SymbolsFile* file() { return &m_file; }
    RegistryFile* registry() { return &m_registry; }
    KeysymTableModel* keysymTable() { return m_keysymTable; }
    Q_SLOT void print(QString message) { qDebug() << message; }

    Q_INVOKABLE QString getSymbolChar(QString symbol) { return xkb_getchar(symbol); }
    Q_INVOKABLE void loadTestVariant() {
        m_file.load(u"/usr/share/xkeyboard-config-2/symbols/us"_s);
    }

    Q_INVOKABLE void noGC(QObject* obj) {
        QQmlEngine::setObjectOwnership(obj, QQmlEngine::CppOwnership);
    }

Q_SIGNALS:
    void fileChanged();
    void error(QString message);
    void notify(QString message);
};
