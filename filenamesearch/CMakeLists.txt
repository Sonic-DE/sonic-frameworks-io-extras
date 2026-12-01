if (BUILD_TESTING)
    add_subdirectory(autotests)
endif()

add_definitions(-DTRANSLATION_DOMAIN=\"kio6_filenamesearch\")

kcoreaddons_add_plugin(kio_filenamesearch INSTALL_NAMESPACE "kf6/kio")

target_link_libraries(kio_filenamesearch KF6::KIOCore KF6::DBusAddons Qt::Network KF6::KIOCore KF6::I18n Sonic::Logging)
target_sources(kio_filenamesearch PRIVATE kio_filenamesearch.cpp)

add_subdirectory(kded)

if(NOT WIN32)
    install(PROGRAMS kio-filenamesearch-grep kio-filenamesearch-find DESTINATION ${KDE_INSTALL_FULL_DATADIR}/kio_filenamesearch/)
endif()
