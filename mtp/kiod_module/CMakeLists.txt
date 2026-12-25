set(kiod_kmtpd_SRCS
    kmtpd.cpp
    mtpdevice.cpp
    mtpstorage.cpp
    mtplister.cpp
)

qt_add_dbus_adaptor(kiod_kmtpd_SRCS ../shared/org.kde.kmtp.daemon.xml kmtpd.h KMTPd)
qt_add_dbus_adaptor(kiod_kmtpd_SRCS ../shared/org.kde.kmtp.device.xml mtpdevice.h MTPDevice)
qt_add_dbus_adaptor(kiod_kmtpd_SRCS ../shared/org.kde.kmtp.storage.xml mtpstorage.h MTPStorage)
qt_add_dbus_adaptor(kiod_kmtpd_SRCS ../shared/org.kde.kmtp.Lister.xml mtplister.h MTPLister)

kcoreaddons_add_plugin(kmtpd INSTALL_NAMESPACE "kf6/kiod" SOURCES ${kiod_kmtpd_SRCS})

target_link_libraries(kmtpd
    kmtp
    KF6::CoreAddons
    KF6::DBusAddons
    KF6::Solid
    KF6::KIOCore
    Qt::Core
    Libmtp::Libmtp
    Sonic::Logging
)

kdbusaddons_generate_dbus_service_file(kiod6 org.kde.kmtpd5 ${KDE_INSTALL_FULL_LIBEXECDIR_KF})
