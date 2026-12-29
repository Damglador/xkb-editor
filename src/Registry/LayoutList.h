#pragma once

#include <QAbstractListModel>
#include <QString>
#include <QStringList>
#include <QXmlStreamReader>
#include <QtXml/qdom.h>

#include "Layout.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class LayoutList : public QAbstractListModel {
    Q_OBJECT

    Q_PROPERTY(int currentIndex READ currentIndex WRITE setCurrentIndex NOTIFY currentIndexChanged)
    Q_PROPERTY(Layout* currentItem READ currentItem NOTIFY currentIndexChanged)

    QList<Layout*> m_layoutList;
    QDomElement m_layoutListElement;
    int m_currentIndex = 0;
    enum Roles {
        NameRole = Qt::UserRole + 1,
        DescriptionRole,
        ShortDescriptionRole,
        CountryListRole,
        LanguageListRole,
        VariantListRole,
    };

public:
    LayoutList(QObject* parent = nullptr) : QAbstractListModel(parent) {}

    void load(QDomElement& layoutListElement) {
        m_layoutListElement = layoutListElement;
        clear();
        beginResetModel();
        ForEveryChild(m_layoutListElement, u"layout"_s) {
            // Populate Layout list using layout elements
            m_layoutList.append(new Layout(e, this));
        }
        endResetModel();
        Q_EMIT currentIndexChanged();
    }

    Layout* currentItem() { return m_layoutList.value(m_currentIndex); }

    int currentIndex() { return m_currentIndex; }

    void setCurrentIndex(int value) {
        if (value != m_currentIndex) {
            m_currentIndex = value;
            Q_EMIT currentIndexChanged();
        }
    }

    Q_INVOKABLE void clear() {
        beginResetModel();
        qDeleteAll(m_layoutList);
        m_layoutList.clear();
        endResetModel();
        Q_EMIT currentIndexChanged();
    }

    Q_INVOKABLE bool remove(const int index) {
        if (!isValid(index)) {
            return false;
        }
        beginRemoveRows(QModelIndex(), index, index);
        m_layoutListElement.removeChild(m_layoutList.value(index)->m_element);
        m_layoutList.remove(index);
        endRemoveRows();
        Q_EMIT currentIndexChanged();
        return true;
    }

    Q_INVOKABLE bool add(const QString& name) {
        if (name.isNull() || name.isEmpty()) {
            return false;
        }
        beginInsertRows(QModelIndex(), m_layoutList.length(), m_layoutList.length());
        m_layoutList.append(Layout::appendTo(m_layoutListElement, name, this));
        endInsertRows();
        Q_EMIT currentIndexChanged();
        return true;
    }

    QHash<int, QByteArray> roleNames() const override {
        return {
            { Qt::UserRole, "layout" },         { NameRole, "name" },
            { DescriptionRole, "description" }, { ShortDescriptionRole, "shortDescription" },
            { CountryListRole, "countryList" }, { LanguageListRole, "languageList" },
            { VariantListRole, "variantList" },
        };
    }

    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override {
        if (!isValid(index)) {
            return QVariant();
        }
        const int row = index.row();
        Layout* layout = m_layoutList.value(row);
        if (layout->isNull()) {
            return QVariant();
        }
        switch (role) {
        case Qt::UserRole: return QVariant::fromValue(layout);
        case Qt::DisplayRole: return QVariant::fromValue(layout->name());
        case NameRole: return QVariant::fromValue(layout->name());
        case DescriptionRole: return QVariant::fromValue(layout->description());
        case ShortDescriptionRole: return QVariant::fromValue(layout->shortDescription());
        case CountryListRole: return QVariant::fromValue(layout->countryList());
        case LanguageListRole: return QVariant::fromValue(layout->languageList());
        case VariantListRole: return QVariant::fromValue(layout->variantList());
        default: return QVariant();
        }
    }

    Q_INVOKABLE Layout* value(const int index) { return m_layoutList.value(index); }

    int rowCount(const QModelIndex& parent = QModelIndex()) const override {
        Q_UNUSED(parent)
        return m_layoutList.count();
    }

Q_SIGNALS:
    void currentIndexChanged();

protected:
    inline bool isValid(const QModelIndex& index) const {
        if (index.isValid() && 0 <= index.row() && index.row() < rowCount())
            return true;
        return false;
    }

    inline bool isValid(const int idx) const {
        if (0 <= idx && idx < rowCount())
            return true;
        return false;
    }
};
} // namespace XkbRegistry
