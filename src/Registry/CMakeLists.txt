add_library(xkb-registry
    STATIC
    macros.h
    Variant.h
    Layout.h
    Registry.h
    LayoutList.h
    ConfigItem.h
)

target_link_libraries(xkb-registry
    PRIVATE
    Qt6::Core
    Qt6::Xml
)
