#include "Variant.h"

namespace IncludeResolver {
struct IncludeEntry {
    QString filePath;
    Variant* variant;
};
struct FileEntry {
    QString filePath;
    QList<Variant*> variants;
};

extern QMap<QString, IncludeEntry> IncludesDB;
extern QMap<QString, FileEntry> FileCache;

void clearCache();
IncludeEntry getIncludeEntry(const Include* include);
QList<Variant*> variantsFromPath(QString filePath, int* error = nullptr, QObject* parent = nullptr);
Variant* variantFromFile(QString filePath, QString variantId);
Variant* variantFromInclude(const Include* include);
bool isAvailable(const Include* include);
} // namespace IncludeResolver
