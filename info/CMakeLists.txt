add_definitions(-DTRANSLATION_DOMAIN=\"kio6_info\")

remove_definitions(-DQT_NO_CAST_FROM_ASCII)

add_library(kio_info MODULE info.cpp)
target_link_libraries(kio_info
    KF6::I18n
    KF6::KIOCore
    Qt::Network
    Sonic::Logging
)
set_target_properties(kio_info PROPERTIES OUTPUT_NAME "info")

install(TARGETS kio_info DESTINATION ${KDE_INSTALL_PLUGINDIR}/kf6/kio)
install( FILES kde-info2html.conf DESTINATION  ${KDE_INSTALL_DATADIR}/kio_info )
install( PROGRAMS kde-info2html DESTINATION  ${KDE_INSTALL_DATADIR}/kio_info )
