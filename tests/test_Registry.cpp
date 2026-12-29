#include <QDebug>
#include <QObject>
#include <QString>
#include <QTest>
#include <qlogging.h>

#include "Registry/Registry.h"

using namespace Qt::Literals::StringLiterals;
using namespace XkbRegistry;

class TestRegistry : public QObject {
    Q_OBJECT
private Q_SLOTS:
    void test() {
        RegistryFile file;
        file.load(u"/usr/share/xkeyboard-config-2/rules/evdev.xml"_s);
        for (int i = 0; i < file.layoutList()->rowCount(); i++) {
            Layout* layout = file.layoutList()->value(i);
            qDebug() << layout->name() << layout->description() << layout->shortDescription()
                     << layout->countryList().join(u", ") << layout->languageList().join(u", ");
        }
    }
};

QTEST_APPLESS_MAIN(TestRegistry)
#include "test_Registry.moc"
