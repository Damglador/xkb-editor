#include "Include.h"
#include "IncludeResolver.h"

Include::Include(QString path, QString variant, QObject* parent) : QObject(parent) {
    m_path = path;
    m_variant = variant;
    init();
}
Include::Include(QString path, QObject* parent) : QObject(parent) {
    m_path = path;
    init();
}

void Include::init() {
    connect(this, &Include::pathChanged, this, &Include::fileChanged);
    connect(this, &Include::variantChanged, this, &Include::fileChanged);
}

QString Include::file() const {
    return IncludeResolver::getIncludeEntry(this).filePath;
}

QString Include::toString() const {
    return m_variant.isEmpty() ? m_path : m_path + u"("_s + m_variant + u")"_s;
}

Include* Include::fromString(const QString string, QObject* parent) {
    if (string.isEmpty())
        return nullptr;

    QRegularExpression re(uR"((.*)\((.*)\)$)"_s);
    QRegularExpressionMatch match = re.match(string);
    if (match.hasMatch()) {
        return new Include(match.captured(1), match.captured(2), parent);
    } else {
        return new Include(string, parent);
    }
}
