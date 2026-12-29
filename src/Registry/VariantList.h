#pragma once

#include <QAbstractListModel>
#include <QDomElement>
#include <QString>

#include "Variant.h"
#include "macros.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {

class VariantList : public QAbstractListModel {
    Q_OBJECT

    QList<Variant*> m_variantList;
    QDomElement m_variantListElement;

    enum Roles {
        NameRole = Qt::UserRole + 1,
        DescriptionRole,
        ShortDescriptionRole,
        CountryListRole,
        LanguageListRole,
    };

public:
    VariantList(QObject* parent = nullptr) : QAbstractListModel(parent) {}

    void load(QDomElement& variantListElement) {
        m_variantListElement = variantListElement;
        clear();
        beginResetModel();
        ForEveryChild(m_variantListElement, u"variant"_s) {
            // Populate Variant list using variant elements
            m_variantList.append(new Variant(e, this));
        }
        endResetModel();
    }

    Q_INVOKABLE void clear() {
        beginResetModel();
        qDeleteAll(m_variantList);
        m_variantList.clear();
        endResetModel();
    }

    Q_INVOKABLE bool remove(const int index) {
        if (!isValid(index)) {
            return false;
        }
        beginRemoveRows(QModelIndex(), index, index);
        m_variantListElement.removeChild(m_variantList.value(index)->m_element);
        m_variantList.remove(index);
        endRemoveRows();
        return true;
    }

    Q_INVOKABLE bool remove(Variant* variant) {
        return remove(m_variantList.indexOf(variant));
    }

    Q_INVOKABLE bool add(const QString& name) {
        if (name.isNull() || name.isEmpty()) {
            return false;
        }
        beginInsertRows(QModelIndex(), m_variantList.length(), m_variantList.length());
        m_variantList.append(Variant::appendTo(m_variantListElement, name, this));
        endInsertRows();
        return true;
    }

    QHash<int, QByteArray> roleNames() const override {
        return {
            { Qt::UserRole, "variant" },        { NameRole, "name" },
            { DescriptionRole, "description" }, { ShortDescriptionRole, "shortDescription" },
            { CountryListRole, "countryList" }, { LanguageListRole, "languageList" },
        };
    }

    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override {
        if (!isValid(index)) {
            return QVariant();
        }
        const int row = index.row();
        Variant* variant = m_variantList.value(row);
        if (variant->isNull()) {
            return QVariant();
        }
        switch (role) {
        case Qt::UserRole: return QVariant::fromValue(variant);
        case Qt::DisplayRole: return QVariant::fromValue(variant->name());
        case NameRole: return QVariant::fromValue(variant->name());
        case DescriptionRole: return QVariant::fromValue(variant->description());
        case ShortDescriptionRole: return QVariant::fromValue(variant->shortDescription());
        case CountryListRole: return QVariant::fromValue(variant->countryList());
        case LanguageListRole: return QVariant::fromValue(variant->languageList());
        default: return QVariant();
        }
    }

    Q_INVOKABLE Variant* value(const int index) { return m_variantList.value(index); }

    int rowCount(const QModelIndex& parent = QModelIndex()) const override {
        Q_UNUSED(parent)
        return m_variantList.count();
    }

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
