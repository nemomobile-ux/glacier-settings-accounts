file(GLOB TS_FILES "${CMAKE_CURRENT_SOURCE_DIR}/*.ts")

if(TS_FILES)
    qt6_add_translation(QM_FILES ${TS_FILES})
    add_custom_target(glacieraccounts_translations ALL DEPENDS ${QM_FILES})
    install(FILES ${QM_FILES} DESTINATION ${CMAKE_INSTALL_DATADIR}/translations)
endif()
