set(PLUGIN_TARGET glaciergoogleaccountsplugin)

add_library(${PLUGIN_TARGET} SHARED
    googleauthhelper.cpp
    plugin.cpp
)

target_link_libraries(${PLUGIN_TARGET}
    Qt6::Core
    Qt6::DBus
    Qt6::Qml
    PkgConfig::ACCOUNTSQT
    PkgConfig::SIGNONQT
)

set(QML_MODULE_DIR ${CMAKE_INSTALL_LIBDIR}/qt6/qml/org/nemomobile/glacier/accounts/google)

install(TARGETS ${PLUGIN_TARGET}
    LIBRARY DESTINATION ${QML_MODULE_DIR}
)

install(FILES qmldir
    DESTINATION ${QML_MODULE_DIR}
)
