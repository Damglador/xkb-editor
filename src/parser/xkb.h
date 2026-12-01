#include "Types/Variant.h"

using namespace std;

int variantsFromString(string content, QList<Variant*>* list, QObject* parent = nullptr);
int variantsFromFile(QString filePath, QList<Variant*>* list, QObject* parent = nullptr);
