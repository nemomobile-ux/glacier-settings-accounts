set(TARGET glacieraccounts)

set(SOURCES
    account.cpp
    accountmanager.cpp
    accountmodel.cpp
    globalaccountmanager_p.cpp
    globaltranslatorcache_p.cpp
    provider.cpp
    providerhelper.cpp
    providermodel.cpp
    service.cpp
    servicetype.cpp
    servicemodel.cpp
    signinparameters.cpp
    accountauthenticator.cpp
    accountvalue.cpp
)

set(HEADERS
    account.h
    accountmanager.h
    accountmanager_p.h
    accountmodel.h
    account_p.h
    accountvalueencoding_p.h
    accountvalueencryption_osslevp_p.h
    accountvalueencryption_p.h
    accountvalueencryption_qca_p.h
    globalaccountmanager_p.h
    globaltranslatorcache_p.h
    provider.h
    providerhelper.h
    providermodel.h
    service.h
    servicetype.h
    servicemodel.h
    signinparameters.h
    accountauthenticator_p.h
    accountauthenticator.h
    accountvalue.h
)

if(WITH_BUTEO)
    list(APPEND SOURCES
        accountsyncmanager.cpp
        accountsyncoptions.cpp
    )
    list(APPEND HEADERS
        accountsyncmanager.h
        accountsyncoptions.h
        accountsyncoptions_p.h
    )
endif()

add_library(${TARGET} SHARED ${SOURCES} ${HEADERS})
add_library(Glacier::Accounts ALIAS ${TARGET})

set_target_properties(${TARGET} PROPERTIES
    OUTPUT_NAME ${TARGET}
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
    EXPORT_NAME Accounts
)

target_include_directories(${TARGET}
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/glacier-accounts>
)

target_link_libraries(${TARGET}
    PUBLIC
        Qt6::Core
        Qt6::Qml
        Qt6::DBus
        Qt6::Xml
        PkgConfig::ACCOUNTSQT
        PkgConfig::SIGNONQT
)

if(WITH_BUTEO)
    target_link_libraries(${TARGET} PRIVATE PkgConfig::BUTEOSYNCFW)
    target_compile_definitions(${TARGET} PUBLIC HAVE_BUTEO)
endif()

install(TARGETS ${TARGET}
    EXPORT GlacierAccountsTargets
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/glacier-accounts
)

set(PUBLIC_HEADERS
    account.h
    accountmanager.h
    provider.h
    service.h
    servicetype.h
    signinparameters.h
    accountauthenticator.h
    accountvalue.h
)

if(WITH_BUTEO)
    list(APPEND PUBLIC_HEADERS
        accountsyncmanager.h
        accountsyncoptions.h
    )
endif()

install(FILES ${PUBLIC_HEADERS}
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/glacier-accounts
)

configure_file(glacieraccounts.pc.in glacieraccounts.pc @ONLY)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/glacieraccounts.pc
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/pkgconfig
)

install(EXPORT GlacierAccountsTargets
    FILE GlacierAccountsTargets.cmake
    NAMESPACE Glacier::
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/GlacierAccounts
)

