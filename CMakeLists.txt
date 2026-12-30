cmake_minimum_required(VERSION 3.16)

project(glacier-components-accounts
    VERSION 0.1.0
    DESCRIPTION "Glacier Accounts QML components"
    LANGUAGES CXX)

include(FeatureSummary)
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Default install prefix" FORCE)
endif()

set(QT_MIN_VERSION "6.0.0")
find_package(Qt6 COMPONENTS Core DBus Gui Qml Xml LinguistTools REQUIRED)
find_package(PkgConfig REQUIRED)

pkg_check_modules(ACCOUNTSQT REQUIRED accounts-qt6 IMPORTED_TARGET)
pkg_check_modules(SIGNONQT REQUIRED libsignon-qt6 IMPORTED_TARGET)

option(WITH_BUTEO "Build with buteo sync manager support" OFF)
if(WITH_BUTEO)
    pkg_check_modules(BUTEOSYNCFW buteosyncfw6 IMPORTED_TARGET)
    if(NOT BUTEOSYNCFW_FOUND)
        pkg_check_modules(BUTEOSYNCFW REQUIRED buteosyncfw5 IMPORTED_TARGET)
    endif()
endif()

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_subdirectory(src)

include(CTest)
if(BUILD_TESTING)
    find_program(QMLSCENE6 qmlscene6)
    if(QMLSCENE6)
        add_test(NAME qml-import
            COMMAND timeout 10 env
                QML2_IMPORT_PATH=${CMAKE_BINARY_DIR}/src/plugin
                LD_LIBRARY_PATH=${CMAKE_BINARY_DIR}/src/lib
                QT_QPA_PLATFORM=offscreen
                ${QMLSCENE6} ${CMAKE_CURRENT_SOURCE_DIR}/tests/smoke/import.qml)
        set_tests_properties(qml-import PROPERTIES PASS_REGULAR_EXPRESSION "IMPORT_OK")
    endif()
endif()

configure_package_config_file(
    ${CMAKE_CURRENT_SOURCE_DIR}/cmake/GlacierAccountsConfig.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/GlacierAccountsConfig.cmake
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/GlacierAccounts
)

write_basic_package_version_file(
    ${CMAKE_CURRENT_BINARY_DIR}/GlacierAccountsConfigVersion.cmake
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/GlacierAccountsConfig.cmake
    ${CMAKE_CURRENT_BINARY_DIR}/GlacierAccountsConfigVersion.cmake
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/GlacierAccounts
)

feature_summary(WHAT ALL FATAL_ON_MISSING_REQUIRED_PACKAGES)
