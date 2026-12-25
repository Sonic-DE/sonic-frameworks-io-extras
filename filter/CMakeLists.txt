remove_definitions(-DQT_NO_CAST_FROM_ASCII)

add_library(kio_filter MODULE)
set_target_properties(kio_filter PROPERTIES
    OUTPUT_NAME "filter"
)

target_sources(kio_filter PRIVATE filter.cpp)

target_link_libraries(kio_filter KF6::Archive KF6::KIOCore Qt::Network Sonic::Logging)

install(TARGETS kio_filter DESTINATION ${KDE_INSTALL_PLUGINDIR}/kf6/kio)
