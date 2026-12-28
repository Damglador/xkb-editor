#pragma once

#include <QtXml/qdom.h>

#include "Registry/ConfigItem.h"

using namespace Qt::Literals::StringLiterals;

namespace XkbRegistry {
class Variant : public ConfigItem {
    Variant(QDomElement& variantElement, QObject* parent = nullptr)
        : ConfigItem(variantElement, parent) {};
};
} // namespace XkbRegistry
