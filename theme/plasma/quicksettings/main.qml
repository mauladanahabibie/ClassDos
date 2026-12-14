/*
 * Class DOS Quick Settings — single-layer frosted dark glassmorphism popup
 * (PlasmaCore.Dialog NoBackground + KWin GL2 blur-behind), cohesive monochrome
 * SVG icons, real interactive toggles/sliders, native KDE DND, and confirmation
 * modal for Apache & MariaDB.
 */
import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.core 2.1 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.plasmoid 2.0
import org.kde.notificationmanager 1.0 as NotificationManager

Item {
    id: root
    readonly property color textColor: "#F5F3F8"
    readonly property color subColor: "#A8AFC9"
    readonly property color metaColor: "#78809C"
    readonly property color emerald: "#4ade80"
    readonly property color rose: "#C85B7B"
    readonly property string iconBase: "file:///usr/share/class-dos/icons/"

    property int cmdSeq: 0
    property double lastHiddenMs: 0
    property bool volDragging: false
    property bool brightDragging: false
    property bool wifiOn: false
    property string wifiSsid: ""
    property bool btOn: false
    property string btLabel: "Mati"
    property bool dndOn: false
    property bool nightOn: false
    property bool airplaneOn: false
    property int volumeVal: 100
    property int brightVal: 100
    property bool batteryPresent: false
    property int batteryPct: 0
    property string batteryTime: ""
    property bool webstackOn: false
    property string powerProfile: "balanced"
    property string powerLabel: "Seimbang"

    Plasmoid.preferredRepresentation: Plasmoid.compactRepresentation

    NotificationManager.Settings {
        id: notifSettings
        onNotificationsInhibitedUntilChanged: root.syncDndFromSettings()
    }

    function syncDndFromSettings() {
        var u = notifSettings.notificationsInhibitedUntil;
        root.dndOn = (u instanceof Date && !isNaN(u.getTime()) && u.getTime() > Date.now());
    }

    function toggleDnd() {
        if (root.dndOn) {
            notifSettings.notificationsInhibitedUntil = new Date(0);
            notifSettings.save();
            root.dndOn = false;
        } else {
            var d = new Date();
            d.setFullYear(d.getFullYear() + 1);
            notifSettings.notificationsInhibitedUntil = d;
            notifSettings.save();
            root.dndOn = true;
        }
    }

    PlasmaCore.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: {
            if (data["stdout"] !== undefined && data["stdout"].length > 0) {
                try {
                    var s = JSON.parse(data["stdout"]);
                    root.wifiOn = !!s.wifi;
                    root.wifiSsid = s.wifi_ssid || "";
                    root.btOn = !!s.bluetooth;
                    root.btLabel = s.bluetooth_label || (root.btOn ? "Aktif" : "Mati");
                    root.nightOn = !!s.nightcolor;
                    root.airplaneOn = !!s.airplane;
                    if (!root.volDragging) {
                        root.volumeVal = s.volume !== undefined ? s.volume : root.volumeVal;
                    }
                    if (!root.brightDragging) {
                        root.brightVal = s.brightness !== undefined ? s.brightness : root.brightVal;
                    }
                    root.batteryPresent = !!(s.battery && s.battery.present);
                    root.batteryPct = (s.battery && s.battery.percent) || 0;
                    root.batteryTime = (s.battery && s.battery.time) || "";
                    root.webstackOn = !!s.webstack;
                    root.powerProfile = s.power_profile || "balanced";
                    root.powerLabel = s.power_label || "Seimbang";
                } catch (e) {}
            }
            execSource.disconnectSource(sourceName);
        }
    }

    function refresh() {
        root.syncDndFromSettings();
        execSource.connectSource("/usr/local/bin/classdos-quicksettings --seq " + (++root.cmdSeq));
    }

    function runCmd(args) {
        execSource.connectSource("/usr/local/bin/classdos-quicksettings " + args + " --seq " + (++root.cmdSeq));
    }

    function applyBlur() {
        execSource.connectSource("/usr/local/bin/classdos-quicksettings blur-popup --seq " + (++root.cmdSeq));
    }

    Timer { interval: 5000; running: true; repeat: true; onTriggered: root.refresh() }
    Component.onCompleted: root.refresh()

    Plasmoid.compactRepresentation: Item {
        id: compactRoot
        implicitWidth: 26
        implicitHeight: 26

        Image {
            anchors.centerIn: parent
            width: 19
            height: 19
            source: root.iconBase + "control-panel.svg"
            sourceSize: Qt.size(38, 38)
            fillMode: Image.PreserveAspectFit
            smooth: true
            opacity: compactMa.containsMouse || qsDialog.visible ? 1.0 : 0.90
            Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
        }

        MouseArea {
            id: compactMa
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                if (Date.now() - root.lastHiddenMs < 300) {
                    return;
                }
                if (qsDialog.visible) {
                    qsDialog.visible = false;
                } else {
                    root.refresh();
                    qsDialog.visualParent = compactRoot;
                    qsDialog.visible = true;
                    qsDialog.requestActivate();
                    qsMainItem.forceActiveFocus();
                    blurTimer.restart();
                }
            }
        }
    }

    Timer {
        id: blurTimer
        interval: 140
        repeat: false
        onTriggered: {
            if (qsDialog.visible) {
                root.applyBlur();
            }
        }
    }

    PlasmaCore.Dialog {
        id: qsDialog
        title: "ClassDOSQuickSettingsPopup"
        visible: false
        type: PlasmaCore.Dialog.PopupMenu
        hideOnWindowDeactivate: true
        backgroundHints: PlasmaCore.Dialog.NoBackground
        location: PlasmaCore.Types.TopEdge
        onVisibleChanged: {
            if (visible) {
                qsDialog.requestActivate();
                qsMainItem.forceActiveFocus();
                root.applyBlur();
                blurTimer.restart();
            } else {
                root.lastHiddenMs = Date.now();
            }
        }

        mainItem: Item {
            id: qsMainItem
            focus: true
            Keys.onEscapePressed: qsDialog.visible = false
            width: 364
            height: 416
            implicitWidth: 364
            implicitHeight: 416

            // Single-layer frosted dark glass container (zero double border)
            Rectangle {
                id: glassShell
                anchors.fill: parent
                anchors.margins: 4
                radius: 14
                color: Qt.rgba(0.078, 0.094, 0.149, 0.78)
                border.color: Qt.rgba(1, 1, 1, 0.14)
                border.width: 1

                // Subtle 1px top specular highlight sheen
                Rectangle {
                    anchors.top: parent.top
                    anchors.topMargin: 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    height: 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.24) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 11

                    // Header: avatar + user left, borderless gear + logout far right
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            implicitWidth: 34
                            implicitHeight: 34
                            radius: 17
                            color: "#b85472"
                            border.color: Qt.rgba(1, 1, 1, 0.18)
                            border.width: 1
                            Image {
                                anchors.centerIn: parent
                                width: 18
                                height: 21
                                source: "file:///usr/share/class-dos/dos-white-tight.png"
                                sourceSize: Qt.size(48, 56)
                                fillMode: Image.PreserveAspectFit
                                mipmap: true
                                smooth: true
                            }
                        }

                        ColumnLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 1
                            PlasmaComponents3.Label {
                                text: "classdos@trpl1d"
                                color: root.textColor
                                font.bold: true
                                font.pointSize: 10
                            }
                            PlasmaComponents3.Label {
                                text: "Kelompok 4"
                                color: root.subColor
                                font.pointSize: 8
                            }
                        }

                        Item { Layout.fillWidth: true }

                        RowLayout {
                            spacing: 4
                            HeaderIconBtn {
                                iconUrl: root.iconBase + "settings-gear.svg"
                                tooltipText: "Pengaturan"
                                onClicked: {
                                    qsDialog.visible = false;
                                    root.runCmd("open-settings");
                                }
                            }
                            HeaderIconBtn {
                                iconUrl: root.iconBase + "lock.svg"
                                tooltipText: "Kunci Layar"
                                onClicked: {
                                    qsDialog.visible = false;
                                    root.runCmd("lock");
                                }
                            }
                            HeaderIconBtn {
                                iconUrl: root.iconBase + "logout-door.svg"
                                tooltipText: "Keluar Sesi"
                                onClicked: {
                                    qsDialog.visible = false;
                                    root.runCmd("logout");
                                }
                            }
                            HeaderIconBtn {
                                iconUrl: root.iconBase + "power.svg"
                                tooltipText: "Matikan / Mulai Ulang"
                                destructive: true
                                onClicked: {
                                    qsDialog.visible = false;
                                    root.runCmd("shutdown");
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        implicitHeight: 1
                        color: Qt.rgba(1, 1, 1, 0.09)
                    }

                    // 2x3 Frosted Toggle Grid
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        ToggleCard {
                            title: "Wi-Fi"
                            subtitle: root.wifiOn ? (root.wifiSsid || "Aktif") : "Mati"
                            iconUrl: root.iconBase + "wifi.svg"
                            active: root.wifiOn
                            onToggled: root.runCmd("toggle wifi")
                        }
                        ToggleCard {
                            title: "Bluetooth"
                            subtitle: root.btLabel
                            iconUrl: root.iconBase + "bluetooth.svg"
                            active: root.btOn
                            onToggled: root.runCmd("toggle bluetooth")
                        }
                        ToggleCard {
                            title: "Jangan Ganggu"
                            subtitle: root.dndOn ? "Aktif" : "Mati"
                            iconUrl: root.iconBase + "bell.svg"
                            active: root.dndOn
                            onToggled: root.toggleDnd()
                        }
                        ToggleCard {
                            title: "Warna Malam"
                            subtitle: root.nightOn ? "Aktif" : "Mati"
                            iconUrl: root.iconBase + "moon-crescent.svg"
                            active: root.nightOn
                            onToggled: root.runCmd("toggle nightcolor")
                        }
                        ToggleCard {
                            title: "Performa"
                            subtitle: root.powerLabel
                            iconUrl: root.iconBase + "speedometer.svg"
                            active: root.powerProfile !== "power-saver"
                            onToggled: root.runCmd("toggle power")
                        }
                        ToggleCard {
                            title: "Mode Pesawat"
                            subtitle: root.airplaneOn ? "Aktif" : "Mati"
                            iconUrl: root.iconBase + "airplane.svg"
                            active: root.airplaneOn
                            onToggled: root.runCmd("toggle airplane")
                        }
                    }

                    // Volume slider
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Image {
                            Layout.preferredWidth: 15
                            Layout.preferredHeight: 15
                            source: root.iconBase + "volume.svg"
                            sourceSize: Qt.size(30, 30)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            opacity: 0.85
                        }
                        StyledSlider {
                            id: volSlider
                            from: 0; to: 100; stepSize: 1
                            value: root.volumeVal
                            onPressedChanged: root.volDragging = pressed
                            onMoved: {
                                var v = Math.round(value);
                                root.volumeVal = v;
                                root.runCmd("volume " + v);
                            }
                        }
                        PlasmaComponents3.Label {
                            text: root.volumeVal + "%"
                            color: root.textColor
                            font.pointSize: 8.5
                            Layout.preferredWidth: 32
                            horizontalAlignment: Text.AlignRight
                        }
                    }

                    // Brightness slider
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Image {
                            Layout.preferredWidth: 15
                            Layout.preferredHeight: 15
                            source: root.iconBase + "sun.svg"
                            sourceSize: Qt.size(30, 30)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            opacity: 0.85
                        }
                        StyledSlider {
                            id: brightSlider
                            from: 0; to: 100; stepSize: 1
                            value: root.brightVal
                            onPressedChanged: root.brightDragging = pressed
                            onMoved: {
                                var v = Math.round(value);
                                root.brightVal = v;
                                root.runCmd("brightness " + v);
                            }
                        }
                        PlasmaComponents3.Label {
                            text: root.brightVal + "%"
                            color: root.textColor
                            font.pointSize: 8.5
                            Layout.preferredWidth: 32
                            horizontalAlignment: Text.AlignRight
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        implicitHeight: 1
                        color: Qt.rgba(1, 1, 1, 0.08)
                    }

                    // Status row: battery left, tactile frosted webstack pill right
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Image {
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            source: root.iconBase + "battery.svg"
                            sourceSize: Qt.size(28, 28)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            opacity: 0.82
                        }
                        PlasmaComponents3.Label {
                            text: root.batteryPresent ? (root.batteryPct + "%" + (root.batteryTime ? " • " + root.batteryTime + " tersisa" : "")) : "Tanpa baterai (VM)"
                            color: root.subColor
                            font.pointSize: 8.3
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                        Rectangle {
                            id: webstackPill
                            Layout.preferredHeight: 24
                            Layout.preferredWidth: wsRow.implicitWidth + 14
                            implicitHeight: 24
                            implicitWidth: wsRow.implicitWidth + 14
                            radius: 7
                            color: wsMa.containsMouse ? Qt.rgba(1, 1, 1, 0.13) : Qt.rgba(1, 1, 1, 0.06)
                            border.color: wsMa.containsMouse ? "#5862b0" : Qt.rgba(1, 1, 1, 0.11)
                            Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Behavior on border.color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            border.width: 1

                            RowLayout {
                                id: wsRow
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    Layout.preferredWidth: 6
                                    Layout.preferredHeight: 6
                                    implicitWidth: 6
                                    implicitHeight: 6
                                    radius: 3
                                    color: root.webstackOn ? root.emerald : root.rose
                                }
                                PlasmaComponents3.Label {
                                    text: root.webstackOn ? "Apache & MariaDB: Aktif" : "Apache & MariaDB: Mati"
                                    color: root.textColor
                                    font.pointSize: 8.2
                                }
                            }

                            MouseArea {
                                id: wsMa
                                anchors.fill: parent
                                hoverEnabled: true
                                                    onClicked: {
                                    qsDialog.visible = false;
                                    root.runCmd("toggle-webstack");
                                }
                            }
                        }
                    }

                    PlasmaComponents3.Label {
                        text: "Class DOS v1.0.0"
                        color: root.metaColor
                        font.pointSize: 7.5
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }
    }
}
