#define COUNTRY_TAG u"iso3166Id"_s
#define LANGUAGE_TAG u"iso639Id"_s
#define ForEveryChild(element, tag)                                                                \
    for (QDomElement e = element.firstChildElement(tag); !e.isNull(); e = e.nextSiblingElement(tag))
