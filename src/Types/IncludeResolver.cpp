#include <QFileInfo>
#include <qalgorithms.h>

#include "Enums.h"
#include "Variant.h"
#include "macros.h"
#include "xkb.h"
#include "IncludeResolver.h"

namespace IncludeResolver {
QMap<QString, IncludeEntry> IncludesDB;
QMap<QString, FileEntry> FileCache;

void clearCache() {
    for (auto& list : FileCache) {
        qDeleteAll(list.variants);
    }
    FileCache.clear();
    IncludesDB.clear();
}

IncludeEntry getIncludeEntry(const Include* include) {
    if (!IncludesDB.contains(include->toString())) {
        variantFromInclude(include);
    }
    return IncludesDB.value(include->toString());
}

QList<Variant*> variantsFromPath(QString filePath, int* error, QObject* parent) {
    if (FileCache.contains(filePath)) {
        if (error != nullptr)
            *error = SUCESS;
        return FileCache.value(filePath).variants;
    }
    QList<Variant*> list;
    int childerror = variantsFromFile(filePath, &list, parent);
    if (childerror) {
        qDeleteAll(list);
        list.clear();
    } else {
        FileCache.insert(filePath, { filePath, list });
    }

    if (error != nullptr)
        *error = childerror;
    return list;
}

Variant* variantFromFile(QString filePath, QString variantId) {
    QList<Variant*> variants = variantsFromPath(filePath);
    if (variants.isEmpty()) {
        return nullptr;
    }

    if (variantId.isEmpty()) {
        for (auto variant : variants) {
            if (variant->flags() & Enums::Flag::DEFAULT) {
                return variant;
            }
        }
        return variants[0];
    } else {

        for (auto variant : variants) {
            if (variant->id() == variantId) {
                return variant;
            }
        }

        return nullptr;
    }
}

// TODO: resolve variables like %H, %E
Variant* variantFromInclude(const Include* include) {
    if (IncludesDB.contains(include->toString())) {
        return IncludesDB.value(include->toString()).variant;
    }

    const char* path = NULL;
    QStringList candidates;
    Variant* firstMatch = nullptr;
    QString firstMatchPath;

    for (uint i = 0; i < xkb_context_num_include_paths(xkb_context_default); i++) {
        path = xkb_context_include_path_get(xkb_context_default, i);
        if (path == NULL)
            break;
        QFileInfo file(QString::fromLocal8Bit(path) + u"/symbols/"_s + include->path());
        if (!file.exists() || !file.isFile())
            continue;
        candidates.append(file.filePath());
    }
    for (auto candidate : candidates) {
        Variant* variant = variantFromFile(candidate, include->variant());

        if (variant) {
            // The first default we find is the definitive match
            if (variant->flags() & Enums::Flag::DEFAULT) {
                IncludesDB.insert(include->toString(), { candidate, variant });
                return variant;
            }
            // Save first available, if it's unset
            if (!firstMatch) {
                firstMatch = variant;
                firstMatchPath = candidate;
            }
        }
    }
    // If we haven't returned a variant with default flag
    // return the first one we found
    IncludesDB.insert(include->toString(), { firstMatchPath, firstMatch });
    return firstMatch;
}

bool isAvailable(const Include* include) {
    Variant* variant = nullptr;
    if (IncludesDB.contains(include->toString())) {
        variant = IncludesDB.value(include->toString()).variant;
    } else {
        variant = variantFromInclude(include);
    }
    return variant ? true : false;
}

} // namespace IncludeResolver
