set(PLUGIN_TARGET glacieraccountsplugin)

add_library(${PLUGIN_TARGET} SHARED
    plugin.cpp
)

target_link_libraries(${PLUGIN_TARGET}
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Glacier::Accounts
)

set_target_properties(${PLUGIN_TARGET} PROPERTIES
    LIBRARY_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/Glacier/Accounts
)

# Install plugin and module metadata
set(QML_MODULE_DIR ${CMAKE_INSTALL_LIBDIR}/qt6/qml/Glacier/Accounts)

install(TARGETS ${PLUGIN_TARGET}
    LIBRARY DESTINATION ${QML_MODULE_DIR}
)

install(FILES
    qmldir
    plugins.qmltypes
    AccountIcon.qml
    AccountProviderPicker.qml
    AccountProviderPickerDelegate.qml
    AccountsListView.qml
    AccountsListDelegate.qml
    AccountsFlowView.qml
    DESTINATION ${QML_MODULE_DIR}
)

