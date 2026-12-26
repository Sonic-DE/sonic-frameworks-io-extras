// SPDX-FileCopyrightText: 2026 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.ki18n

import org.kde.private.kcms.proxy as Private

KCMUtils.SimpleKCM {
    id: root

    signal autoDetect

    // True while this page stores a proxy. The manual fields then keep their own values: the system
    // configuration uses the same settings, and so does the proxy that is used for all protocols.
    property bool storing: false

    function storeProxy(settingName: string, value: string): void {
        storing = true;
        kcm.proxySettings[settingName] = value;
        storing = false;
    }

    function storeManualProxies(): void {
        if (kcm.proxySettings.proxyType !== Private.KCM.ManualProxy) {
            return;
        }
        for (const proxy of [manualHttp, manualSsl, manualFtp, manualSocks]) {
            storeProxy(proxy.settingName, useGlobalCheckBox.checked ? manualHttp.value : proxy.value);
        }
    }

    Connections {
        target: kcm.proxySettings
        function onProxyTypeChanged(): void {
            root.storeManualProxies();
        }
    }

    readonly property KI18nContext i18nContext: KI18nContext {
        translationDomain: "kio-extras_kcms"
    }

    QQC2.ButtonGroup {
        buttons: [noRadio, detectRadio, autoConfigurationRadio, useSystemRadio, manualRadio]
    }

    header: Kirigami.InlineMessage {
        id: message
        position: Kirigami.InlineMessage.Header
        text: root.i18nContext.i18nc("@info", "Restart running applications to make these changes take effect for them.")
        visible: false

        Connections {
            target: kcm
            function onShowRestartWarning(): void {
                message.visible = true;
            }
        }
    }

    Kirigami.Form {
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: noRadio
                    text: root.i18nContext.i18nc("@label", "No proxy")
                    checked: kcm.proxySettings.proxyType === Private.KCM.NoProxy
                    onClicked: if (checked) kcm.proxySettings.proxyType = Private.KCM.NoProxy

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.proxySettings
                        settingName: "ProxyType"
                    }
                }
            }

            Kirigami.FormEntry {
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    QQC2.RadioButton {
                        id: detectRadio
                        text: root.i18nContext.i18nc("@label", "Detect proxy configuration automatically")
                        checked: kcm.proxySettings.proxyType === Private.KCM.WPADProxy
                        onClicked: if (checked) kcm.proxySettings.proxyType = Private.KCM.WPADProxy

                        KCMUtils.SettingStateBinding {
                            configObject: kcm.proxySettings
                            settingName: "ProxyType"
                        }
                    }
                    Kirigami.ContextualHelpButton {
                        toolTipText: root.i18nContext.i18nc("@info", "Automatic Configuration, also known as Web Proxy Auto-Discovery (WPAD), is almost never the correct configuration. Enabling it when it is not required may slow down network access and make your network less secure. Your network administrator will know whether enabling it is required.")
                    }
                }
            }

            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: autoConfigurationRadio
                    text: root.i18nContext.i18nc("@label", "Use proxy auto-configuration URL")
                    checked: kcm.proxySettings.proxyType === Private.KCM.PACProxy
                    onClicked: if (checked) kcm.proxySettings.proxyType = Private.KCM.PACProxy
                    KCMUtils.SettingStateBinding {
                        configObject: kcm.proxySettings
                        settingName: "ProxyType"
                    }
                }
            }
            Kirigami.FormEntry {
                visible: autoConfigurationRadio.checked
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    QQC2.TextField {
                        id: pacUrl
                        Layout.fillWidth: true
                        text: kcm.proxySettings.proxyConfigScript
                        onTextChanged: kcm.proxySettings.proxyConfigScript = text
                    }
                    QQC2.Button {
                        icon.name: "document-open"
                        text: root.i18nContext.i18nc("@label:button", "Choose file…")
                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.visible: hovered || activeFocus
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        onClicked: fileDialog.open()
                        display: QQC2.Button.IconOnly
                    }
                }
            }

            Kirigami.FormEntry {
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    QQC2.RadioButton {
                        id: useSystemRadio
                        text: root.i18nContext.i18nc("@label", "Use system proxy configuration")
                        Layout.fillWidth: true
                        checked: kcm.proxySettings.proxyType === Private.KCM.EnvVarProxy
                        onClicked: if (checked) kcm.proxySettings.proxyType = Private.KCM.EnvVarProxy
                        KCMUtils.SettingStateBinding {
                            configObject: kcm.proxySettings
                            settingName: "ProxyType"
                        }
                    }
                    QQC2.Button {
                        text: root.i18nContext.i18nc("@action:button", "Auto-Detect")
                        visible: useSystemRadio.checked
                        onClicked: root.autoDetect()
                    }
                }
            }

            SystemProxyConfiguration {
                label: root.i18nContext.i18nc("@label", "HTTP proxy:")
                envs: kcm.httpEnvs
                configKey: "httpProxy"
            }

            SystemProxyConfiguration {
                label: root.i18nContext.i18nc("@label", "SSL proxy:")
                envs: kcm.httpsEnvs
                configKey: "httpsProxy"
            }

            SystemProxyConfiguration {
                label: root.i18nContext.i18nc("@label", "FTP proxy:")
                envs: kcm.ftpEnvs
                configKey: "ftpProxy"
            }

            SystemProxyConfiguration {
                label: root.i18nContext.i18nc("@label", "SOCKS proxy:")
                envs: kcm.socksEnvs
                configKey: "socksProxy"
            }

            SystemProxyConfiguration {
                label: root.i18nContext.i18nc("@label", "Exceptions:")
                subtitle: root.i18nContext.i18nc("@placeholder", "Comma-separated list of IP addresses")
                envs: kcm.noProxyEnvs
                configKey: "noProxyFor"
            }

            Kirigami.FormEntry {
                visible: useSystemRadio.checked
                contentItem: QQC2.CheckBox {
                    id: showEnvValue
                    text: root.i18nContext.i18nc("@label", "Show the value of the environment variables")
                }
            }

            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: manualRadio
                    text: root.i18nContext.i18nc("@label", "Use manually-specified proxy configuration")
                    checked: kcm.proxySettings.proxyType === Private.KCM.ManualProxy
                    onClicked: if (checked) {
                        kcm.proxySettings.proxyType = Private.KCM.ManualProxy;
                        exceptions.store();
                    }

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.proxySettings
                        settingName: "ProxyType"
                    }
                }
            }

            Kirigami.FormSeparator {
                visible: manualRadio.checked
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.Label {
                    text: root.i18nContext.i18nc("@title", "HTTP Proxy")
                }
            }

            ManualProxyUrl {
                id: manualHttp
                ignoreGlobal: true
                settingName: "httpProxy"
                portField: manualHttpPort

            }

            ManualProxyPort {
                id: manualHttpPort
                urlField: manualHttp
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.CheckBox {
                    id: useGlobalCheckBox
                    enabled: manualHttp.urlValue.length > 0
                    text: root.i18nContext.i18nc("@label", "Use this proxy server for all protocols")
                    onToggled: root.storeManualProxies()

                    function load(): void {
                        checked = manualHttp.value.length > 0
                            && [manualSsl, manualFtp, manualSocks].every(proxy => proxy.value === manualHttp.value);
                    }
                }
            }

            Kirigami.FormSeparator {
                visible: manualRadio.checked
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.Label {
                    text: root.i18nContext.i18nc("@title", "SSL Proxy")
                }
            }

            ManualProxyUrl {
                id: manualSsl
                settingName: "httpsProxy"
                portField: manualSslPort
            }

            ManualProxyPort {
                id: manualSslPort
                urlField: manualSsl
            }

            Kirigami.FormSeparator {
                visible: manualRadio.checked
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.Label {
                    text: root.i18nContext.i18nc("@title", "FTP Proxy")
                }
            }

            ManualProxyUrl {
                id: manualFtp
                settingName: "ftpProxy"
                portField: manualFtpPort
            }

            ManualProxyPort {
                id: manualFtpPort
                urlField: manualFtp
            }

            Kirigami.FormSeparator {
                visible: manualRadio.checked
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.Label {
                    text: root.i18nContext.i18nc("@title", "SOCKS Proxy")
                }
            }

            ManualProxyUrl {
                id: manualSocks
                settingName: "socksProxy"
                portField: manualSocksPort
            }

            ManualProxyPort {
                id: manualSocksPort
                urlField: manualSocks
            }

            Kirigami.FormSeparator {
                visible: manualRadio.checked
            }

            Kirigami.FormEntry {
                visible: manualRadio.checked
                subtitle: root.i18nContext.i18nc("@placeholder", "Comma-separated list of IP addresses")
                contentItem: QQC2.TextField {
                    id: exceptions
                    Kirigami.FormData.label: root.i18nContext.i18nc("@label", "Exceptions:")

                    // The system configuration uses the same setting, so this list keeps its own value.
                    property string value

                    function load(): void {
                        value = kcm.proxySettings.proxyType === Private.KCM.EnvVarProxy ? "" : kcm.proxySettings.noProxyFor;
                    }

                    function store(): void {
                        root.storeProxy("noProxyFor", value);
                    }

                    text: value
                    onTextEdited: {
                        value = text;
                        store();
                    }
                    Component.onCompleted: load()

                    Connections {
                        target: kcm
                        function onSettingsLoaded(): void {
                            exceptions.load();
                        }
                    }

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.proxySettings
                        settingName: "NoProxyFor"
                    }
                }
            }
            Kirigami.FormEntry {
                visible: manualRadio.checked
                contentItem: QQC2.CheckBox {
                    enabled: exceptions.text.length > 0
                    checked: kcm.proxySettings.useReverseProxy
                    onCheckedChanged: kcm.proxySettings.useReverseProxy = checked
                    text: root.i18nContext.i18nc("@label", "Use proxy settings only for addresses in the exceptions list")

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.proxySettings
                        settingName: "UseReverseProxy"
                    }
                }
            }
        }
    }

    component ManualProxyUrl : Kirigami.FormEntry {
        id: configuration

        property string value
        property bool ignoreGlobal: false
        required property string settingName
        required property ManualProxyPort portField

        readonly property string urlValue: urlField.text
        readonly property int portValue: portField.value

        // Follows the setting, so that Reset and Defaults reach the fields after they were edited.
        readonly property string storedValue: kcm.proxySettings[settingName]

        onStoredValueChanged: if (!root.storing) {
            value = storedValue;
            useGlobalCheckBox.load();
        }

        visible: manualRadio.checked

        function updateValue(): void  {
            if (urlField.text.length > 0) {
                configuration.value = urlField.text + (portField.value !== 0 ? (" " + portField.value)  : "");
            } else {
                configuration.value = "";
            }
            root.storeManualProxies();
        }

        contentItem: QQC2.TextField {
            id: urlField
            Binding {
                when: useGlobalCheckBox.checked && !configuration.ignoreGlobal
                urlField.text: manualHttp.urlValue
            }
            text: configuration.value.split(" ")[0]
            onTextEdited: configuration.updateValue()
            Kirigami.FormData.label: root.i18nContext.i18nc("@label", "Url:")

            KCMUtils.SettingStateBinding {
                configObject: kcm.proxySettings
                settingName: configuration.settingName
                extraEnabledConditions: !useGlobalCheckBox.checked  || configuration.ignoreGlobal
            }
        }
    }

    component ManualProxyPort : Kirigami.FormEntry {
        id: manualProxyPort
        required property ManualProxyUrl urlField
        property alias value : portSpinBox.value

        visible: manualRadio.checked

        contentItem: QQC2.SpinBox {
            id: portSpinBox

            Binding {
                when: useGlobalCheckBox.checked && !manualProxyPort.urlField.ignoreGlobal
                portSpinBox.value: manualHttp.portValue
            }
            Kirigami.FormData.label: root.i18nContext.i18nc("@label", "Port:")
            from: 0
            to: 65535
            // Not every style leaves out the group separators: a port is "8080", never "8,080".
            locale: {
                const portLocale = Qt.locale();
                portLocale.numberOptions |= Locale.OmitGroupSeparator;
                return portLocale;
            }
            value: parseInt(manualProxyPort.urlField.value.split(" ")[1])
            onValueModified: manualProxyPort.urlField.updateValue()

            KCMUtils.SettingStateBinding {
                configObject: kcm.proxySettings
                settingName: manualProxyPort.urlField.settingName
                extraEnabledConditions: !useGlobalCheckBox.checked  || manualProxyPort.urlField.ignoreGlobal
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: root.i18nContext.i18nc("@title:dialog", "Open Proxy Auto-Configuration File")
        nameFilters: [root.i18nContext.i18nc("@label", "Proxy auto-configuration files (*.pac)")]
        fileMode: FileDialog.OpenFile
        onAccepted: pacUrl.text = selectedFile.toString().slice("file://".length)
    }

    component SystemProxyConfiguration : Kirigami.FormEntry {
        id: systemProxy

        required property string label
        required property string configKey
        required property list<string> envs

        // The settings hold a system proxy only if that type is selected. Otherwise they belong to the
        // manual configuration, and this field starts empty.
        function load(): void {
            if (kcm.proxySettings.proxyType === Private.KCM.EnvVarProxy) {
                textField.value = kcm.proxySettings[configKey];
                textField.resolvedValue = kcm.autoDetectResolve(systemProxy.envs);
            } else {
                textField.value = "";
            }
        }

        Component.onCompleted: load()

        visible: useSystemRadio.checked
        contentItem: QQC2.TextField {
            id: textField
            Kirigami.FormData.label: systemProxy.label
            property string resolvedValue
            property string value

            // Only what the user types is stored here, not what load() shows.
            onTextEdited: {
                value = text;
                root.storeProxy(systemProxy.configKey, value);
            }

            text: showEnvValue.checked ? resolvedValue : value
            enabled: !showEnvValue.checked
        }

        // The type also changes when the settings are loaded, but only the user's choice stores the fields.
        Connections {
            target: useSystemRadio
            function onClicked(): void {
                root.storeProxy(systemProxy.configKey, textField.value);
            }
        }

        Connections {
            target: kcm
            function onSettingsLoaded(): void {
                systemProxy.load();
            }
        }

        Connections {
            target: root
            function onAutoDetect(): void {
                textField.value = kcm.autoDetect(systemProxy.envs);
                textField.resolvedValue = kcm.autoDetectResolve(systemProxy.envs);
                root.storeProxy(systemProxy.configKey, textField.value);
            }
        }
    }
}
