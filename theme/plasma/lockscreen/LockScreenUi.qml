import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.private.sessions 2.0

Item {
    id: lockScreenUi
    focus: true

    property bool hadPrompt: false
    property bool awaitingResponse: false
    property string pendingPassword: ""
    property string passwordText: ""
    property bool showPassword: false
    property string statusError: ""
    property bool sleepBlanked: false
    property date currentTime: new Date()

    readonly property var idDays: ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"]
    readonly property var idMonths: [
        "Januari", "Februari", "Maret", "April", "Mei", "Juni",
        "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ]

    function pad2(n) { return n < 10 ? "0" + n : "" + n; }
    function formatTime(d) { return pad2(d.getHours()) + ":" + pad2(d.getMinutes()); }
    function formatDate(d) { return idDays[d.getDay()] + ", " + d.getDate() + " " + idMonths[d.getMonth()]; }

    function submitPassword() {
        var pw = lockScreenUi.passwordText;
        if (!pw || pw.length === 0) {
            statusError = "Masukkan kata sandi terlebih dahulu";
            return;
        }
        statusError = "";
        if (awaitingResponse) {
            awaitingResponse = false;
            authenticator.respond(pw);
        } else {
            pendingPassword = pw;
            authenticator.tryUnlock();
        }
    }

    Keys.onPressed: {
        if (lockScreenUi.sleepBlanked) {
            lockScreenUi.sleepBlanked = false;
            event.accepted = true;
            return;
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            lockScreenUi.submitPassword();
            event.accepted = true;
        } else if (event.key === Qt.Key_Backspace) {
            if (lockScreenUi.passwordText.length > 0) {
                lockScreenUi.passwordText = lockScreenUi.passwordText.slice(0, -1);
            }
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape) {
            lockScreenUi.passwordText = "";
            lockScreenUi.statusError = "";
            event.accepted = true;
        } else if (event.text && event.text.length > 0 && !(event.modifiers & Qt.ControlModifier) && !(event.modifiers & Qt.AltModifier)) {
            if (event.text.charCodeAt(0) >= 32) {
                lockScreenUi.passwordText += event.text;
                if (lockScreenUi.statusError.length > 0) {
                    lockScreenUi.statusError = "";
                }
                event.accepted = true;
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: lockScreenUi.currentTime = new Date()
    }

    SessionManagement {
        id: sessionManagement
    }

    PlasmaCore.DataSource {
        id: powerExec
        engine: "executable"
        connectedSources: []
        onNewData: disconnectSource(sourceName)
    }

    Connections {
        target: authenticator

        function onPromptForSecret(msg) {
            lockScreenUi.hadPrompt = true;
            if (lockScreenUi.pendingPassword.length > 0) {
                var pw = lockScreenUi.pendingPassword;
                lockScreenUi.pendingPassword = "";
                lockScreenUi.awaitingResponse = false;
                authenticator.respond(pw);
            } else {
                lockScreenUi.awaitingResponse = true;
                lockScreenUi.forceActiveFocus();
            }
        }

        function onPrompt(msg) {
            lockScreenUi.hadPrompt = true;
            lockScreenUi.awaitingResponse = true;
            lockScreenUi.forceActiveFocus();
        }

        function onSucceeded() {
            Qt.quit();
        }

        function onFailed() {
            lockScreenUi.awaitingResponse = false;
            lockScreenUi.pendingPassword = "";
            lockScreenUi.hadPrompt = false;
            lockScreenUi.passwordText = "";
            lockScreenUi.statusError = "Kata sandi salah. Silakan coba lagi.";
            shakeAnim.restart();
            lockScreenUi.forceActiveFocus();
        }

        function onErrorMessage(msg) {
            if (msg && msg.length > 0) {
                lockScreenUi.statusError = msg;
            }
        }
    }

    Component.onCompleted: {
        lockScreenUi.forceActiveFocus();
        Qt.callLater(function() {
            authenticator.tryUnlock();
        });
    }

    // 1. Full-bleed dark twilight mountain wallpaper
    Image {
        id: bgImage
        anchors.fill: parent
        source: "file:///usr/share/wallpapers/ClassDOS/sleep-twilight.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
    }

    // Subtle dark gradient scrim for effortless text legibility
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#28090C14" }
            GradientStop { position: 0.55; color: "#38090C14" }
            GradientStop { position: 1.0; color: "#58080A12" }
        }
    }

    // 2. Main Asymmetric Split Layout (matches reference 1:1)
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Math.max(56, parent.width * 0.065)
        anchors.rightMargin: Math.max(56, parent.width * 0.065)
        anchors.topMargin: 40
        anchors.bottomMargin: 72
        spacing: 48

        // --- LEFT SIDE: BRAND, GIANT CLOCK, DATE, STATUS ---
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            RowLayout {
                spacing: 14
                Image {
                    source: "file:///usr/share/class-dos/dos-white-tight.png"
                    sourceSize.height: 36
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }
                Text {
                    text: "Class DOS"
                    color: "#EEF0F7"
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }
            }

            Item { height: 22 }

            Text {
                text: lockScreenUi.formatTime(lockScreenUi.currentTime)
                color: "#FFFFFF"
                font.family: "IBM Plex Sans"
                font.pixelSize: Math.round(Math.min(96, Math.max(72, lockScreenUi.width * 0.072)))
                font.weight: Font.Normal
                font.letterSpacing: -2
            }

            Text {
                text: lockScreenUi.formatDate(lockScreenUi.currentTime)
                color: "#F2F4FA"
                font.family: "IBM Plex Sans"
                font.pixelSize: 21
                font.weight: Font.DemiBold
                Layout.topMargin: 2
            }

            Rectangle {
                Layout.topMargin: 22
                Layout.bottomMargin: 18
                Layout.preferredWidth: Math.min(430, parent.width * 0.85)
                height: 1
                color: "#38FFFFFF"
            }

            Text {
                text: "Mode Sleep & Kunci aktif, semua sesi disimpan"
                color: "#C4CADB"
                font.family: "IBM Plex Sans"
                font.pixelSize: 13
            }

            Text {
                Layout.topMargin: 5
                text: "Class DOS DevHub & Web Stack (Apache2 · MariaDB) siap dilanjutkan"
                color: "#9AA2B8"
                font.family: "IBM Plex Sans"
                font.pixelSize: 12
            }
        }

        // --- RIGHT SIDE: GLASSMORPHIC AUTH CARD ---
        Rectangle {
            id: authCard
            Layout.preferredWidth: 368
            Layout.preferredHeight: 332
            Layout.alignment: Qt.AlignVCenter
            radius: 12
            color: "#D91C2030"
            border.color: "#28FFFFFF"
            border.width: 1

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: authCard; property: "anchors.horizontalCenterOffset"; to: -8; duration: 55 }
                NumberAnimation { target: authCard; property: "anchors.horizontalCenterOffset"; to: 8; duration: 55 }
                NumberAnimation { target: authCard; property: "anchors.horizontalCenterOffset"; to: -5; duration: 45 }
                NumberAnimation { target: authCard; property: "anchors.horizontalCenterOffset"; to: 0; duration: 45 }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 28
                spacing: 0

                // Circular Class DOS Avatar Emblem
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 82
                    height: 82
                    radius: 41
                    color: "#262C42"
                    border.color: "#2EFFFFFF"
                    border.width: 1

                    Image {
                        anchors.centerIn: parent
                        source: "file:///usr/share/class-dos/dos-white-tight.png"
                        sourceSize.height: 44
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }

                Item { height: 18 }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName.length > 0 ? kscreenlocker_userName : "classdos"
                    color: "#FFFFFF"
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 3
                    text: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName.length > 0 ? kscreenlocker_userName : "classdos") + "@classdos"
                    color: "#8E96AE"
                    font.family: "IBM Plex Mono"
                    font.pixelSize: 12
                }

                Item { height: 22 }

                // Sleek Dark Password Box + Inline Submit Arrow (no TextInput -> zero Qt VirtualKeyboard popup!)
                Rectangle {
                    Layout.fillWidth: true
                    height: 44
                    radius: 8
                    color: "#E0121521"
                    border.color: lockScreenUi.activeFocus ? "#6A78D1" : "#26FFFFFF"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 6
                        spacing: 8

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2

                                // Blinking caret BEFORE placeholder when empty so user immediately knows input is ready
                                Rectangle {
                                    width: 1.5
                                    height: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: "#8B98F0"
                                    visible: lockScreenUi.activeFocus && lockScreenUi.passwordText.length === 0
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: lockScreenUi.activeFocus && lockScreenUi.passwordText.length === 0
                                        NumberAnimation { to: 0.1; duration: 520 }
                                        NumberAnimation { to: 1.0; duration: 520 }
                                    }
                                }

                                Text {
                                    text: lockScreenUi.passwordText.length > 0
                                          ? (lockScreenUi.showPassword
                                             ? lockScreenUi.passwordText
                                             : new Array(lockScreenUi.passwordText.length + 1).join("•"))
                                          : "Kata sandi..."
                                    color: lockScreenUi.passwordText.length > 0 ? "#F4F6FC" : "#687089"
                                    font.family: "IBM Plex Sans"
                                    font.pixelSize: (lockScreenUi.passwordText.length > 0 && !lockScreenUi.showPassword) ? 18 : 14
                                    font.letterSpacing: (lockScreenUi.passwordText.length > 0 && !lockScreenUi.showPassword) ? 2 : 0
                                }

                                // Blinking caret AFTER password text when typing
                                Rectangle {
                                    width: 1.5
                                    height: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: "#8B98F0"
                                    visible: lockScreenUi.activeFocus && lockScreenUi.passwordText.length > 0
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: lockScreenUi.activeFocus && lockScreenUi.passwordText.length > 0
                                        NumberAnimation { to: 0.1; duration: 520 }
                                        NumberAnimation { to: 1.0; duration: 520 }
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.IBeamCursor
                                onClicked: lockScreenUi.forceActiveFocus()
                            }
                        }

                        // Eye icon toggle to show / hide password (crisp SVG)
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 6
                            color: eyeMa.containsMouse ? "#282E46" : "transparent"
                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }

                            Image {
                                anchors.centerIn: parent
                                width: 17
                                height: 17
                                source: lockScreenUi.showPassword
                                        ? "file:///usr/share/class-dos/icons/eye.svg"
                                        : "file:///usr/share/class-dos/icons/eye-off.svg"
                                sourceSize.width: 34
                                sourceSize.height: 34
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                            }

                            MouseArea {
                                id: eyeMa
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    lockScreenUi.showPassword = !lockScreenUi.showPassword;
                                    lockScreenUi.forceActiveFocus();
                                }
                            }
                        }

                        Rectangle {
                            width: 30
                            height: 30
                            radius: 6
                            color: submitMa.containsMouse ? "#363E5E" : "#252B42"
                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            border.color: "#24FFFFFF"
                            border.width: 1

                            Canvas {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    ctx.strokeStyle = "#E6EAFA";
                                    ctx.lineWidth = 1.8;
                                    ctx.lineCap = "round";
                                    ctx.lineJoin = "round";
                                    ctx.beginPath();
                                    ctx.moveTo(2.5, 7);
                                    ctx.lineTo(11.5, 7);
                                    ctx.moveTo(7.5, 3);
                                    ctx.lineTo(11.5, 7);
                                    ctx.lineTo(7.5, 11);
                                    ctx.stroke();
                                }
                            }

                            MouseArea {
                                id: submitMa
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: lockScreenUi.submitPassword()
                            }
                        }
                    }
                }

                Item { height: 14 }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: lockScreenUi.statusError.length > 0
                          ? lockScreenUi.statusError
                          : "Masukkan kata sandi untuk membangunkan sistem"
                    color: lockScreenUi.statusError.length > 0 ? "#FCA5A5" : "#8E96AE"
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }

    // 3. Bottom-Right Floating Action Bar
    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28
        anchors.bottomMargin: 22
        height: 40
        width: actionRow.implicitWidth + 16
        radius: 8
        color: "#DC171B28"
        border.color: "#24FFFFFF"
        border.width: 1

        RowLayout {
            id: actionRow
            anchors.centerIn: parent
            spacing: 4

            // Tidur (Sleep)
            Rectangle {
                height: 30
                width: sleepRow.implicitWidth + 20
                radius: 6
                color: sleepMa.containsMouse ? "#2B324A" : "transparent"
                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                visible: sessionManagement.canSuspend

                RowLayout {
                    id: sleepRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        source: "file:///usr/share/class-dos/icons/moon-crescent.svg"
                        sourceSize.width: 28
                        sourceSize.height: 28
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }
                    Text {
                        text: "Tidur"
                        color: "#E4E8F5"
                        font.family: "IBM Plex Sans"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
                MouseArea {
                    id: sleepMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { lockScreenUi.sleepBlanked = true; sessionManagement.suspend(); }
                }
            }

            Rectangle { width: 1; height: 16; color: "#22FFFFFF"; visible: sessionManagement.canSuspend && sessionManagement.canReboot }

            // Mulai Ulang (Reboot immediately)
            Rectangle {
                height: 30
                width: rebootRow.implicitWidth + 20
                radius: 6
                color: rebootMa.containsMouse ? "#2B324A" : "transparent"
                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                visible: sessionManagement.canReboot

                RowLayout {
                    id: rebootRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        source: "file:///usr/share/class-dos/icons/restart.svg"
                        sourceSize.width: 28
                        sourceSize.height: 28
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }
                    Text {
                        text: "Mulai Ulang"
                        color: "#E4E8F5"
                        font.family: "IBM Plex Sans"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
                MouseArea {
                    id: rebootMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { powerExec.connectSource("systemctl reboot"); }
                }
            }

            Rectangle { width: 1; height: 16; color: "#22FFFFFF"; visible: sessionManagement.canReboot && sessionManagement.canShutdown }

            // Matikan (Shutdown immediately)
            Rectangle {
                height: 30
                width: shutRow.implicitWidth + 20
                radius: 6
                color: shutMa.containsMouse ? "#3C222D" : "transparent"
                Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
                visible: sessionManagement.canShutdown

                RowLayout {
                    id: shutRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        source: "file:///usr/share/class-dos/icons/power.svg"
                        sourceSize.width: 28
                        sourceSize.height: 28
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }
                    Text {
                        text: "Matikan"
                        color: "#E4E8F5"
                        font.family: "IBM Plex Sans"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
                MouseArea {
                    id: shutMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { powerExec.connectSource("systemctl poweroff"); }
                }
            }
        }
    }


    // 4. Sleep Blackout Overlay (true dark sleep screen in VM; any click or key wakes smoothly)
    Rectangle {
        id: sleepOverlay
        anchors.fill: parent
        z: 999
        color: "#000000"
        opacity: lockScreenUi.sleepBlanked ? 1.0 : 0.0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.InOutQuad } }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                lockScreenUi.sleepBlanked = false;
                lockScreenUi.forceActiveFocus();
            }
        }
    }
}
