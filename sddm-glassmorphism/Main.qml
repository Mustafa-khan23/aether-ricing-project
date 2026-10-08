/**
 * Pixie Glassmorphism SDDM Theme
 * A premium dark glassmorphism login screen with frosted-glass panels,
 * elegant clock, and blue accents.
 *
 * Based on Pixie SDDM by xCaptaiN09
 * Enhanced with glassmorphism design and Qt5/Qt6 compatibility fixes.
 *
 * Key fixes from original Pixie:
 *   - Replaced Qt6-only "import QtQuick.Effects" / MultiEffect with
 *     Qt5-compatible QtGraphicalEffects/FastBlur
 *   - Fixed theme.conf key mismatch: use12HourClock → use24HourClock
 *   - Added missing "textColor" config key
 *   - Removed duplicate accentColor entry
 *   - Fixed metadata.desktop Qt version declarations
 */
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15
import "components"

Rectangle {
    id: container
    width: 1920
    height: 1080
    color: config.backgroundColor || "#0D1117"
    focus: !loginState.visible

    // ── User & Session State ──
    property int userIndex: 0
    property int sessionIndex: 0
    property bool isLoggingIn: false

    Component.onCompleted: {
        if (typeof userModel !== "undefined" && userModel.lastIndex >= 0) userIndex = userModel.lastIndex;
        if (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) sessionIndex = sessionModel.lastIndex;
    }

    // ── Utility ──
    function cleanName(name) {
        if (!name) return "";
        var s = name.toString();
        if (s.endsWith("/")) s = s.substring(0, s.length - 1);
        if (s.indexOf("/") !== -1) s = s.substring(s.lastIndexOf("/") + 1);
        if (s.indexOf(".desktop") !== -1) s = s.substring(0, s.indexOf(".desktop"));
        s = s.replace(/[-_]/g, ' ');
        return s.charAt(0).toUpperCase() + s.slice(1);
    }

    // ── Authentication ──
    function doLogin() {
        if (!loginState.visible || isLoggingIn) return;

        var user = "";
        if (typeof userModel !== "undefined" && userModel.count > 0) {
            var idx = container.userIndex;
            if (idx < 0 || idx >= userModel.count) idx = 0;

            var edit = userModel.data(userModel.index(idx, 0), Qt.EditRole);
            var nameRole = userModel.data(userModel.index(idx, 0), Qt.UserRole + 1);
            var display = userModel.data(userModel.index(idx, 0), Qt.DisplayRole);

            user = edit ? edit.toString() : (nameRole ? nameRole.toString() : (display ? display.toString() : ""));
        }

        if (!user || user === "" || user === "User") {
            user = sddm.lastUser;
        }

        if (!user && typeof userModel !== "undefined" && userModel.count > 0) {
            var firstEdit = userModel.data(userModel.index(0, 0), Qt.EditRole);
            user = firstEdit ? firstEdit.toString() : "";
        }

        if (!user) return;

        container.isLoggingIn = true;
        var pass = passwordField.text;
        var sess = container.sessionIndex;

        if (typeof sessionModel !== "undefined") {
            if (sess < 0 || sess >= sessionModel.count) sess = 0;
        } else {
            sess = 0;
        }

        sddm.login(user.trim(), pass, sess);
        loginTimeout.start();
    }

    Timer {
        id: loginTimeout
        interval: 5000
        onTriggered: container.isLoggingIn = false
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            container.isLoggingIn = false
            loginTimeout.stop()
            loginState.isError = true
            shakeAnimation.start()
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            loginTimeout.stop()
        }
    }

    // ── Color System ──
    property color accentColor: config.accentColor || "#4A9EFF"
    property color baseColor: config.backgroundColor || "#0D1117"
    property color cardColor: config.cardColor || "#1A1F2E"
    property color textColor: config.textColor || "#E8ECF1"
    property color subtextColor: config.subtextColor || "#8B95A5"

    // Glass effect colors
    property color glassBackground: Qt.rgba(0.1, 0.12, 0.18, 0.65)
    property color glassBorder: Qt.rgba(1, 1, 1, 0.08)
    property color glassBorderLight: Qt.rgba(1, 1, 1, 0.15)
    property color inputBackground: Qt.rgba(1, 1, 1, 0.06)
    property color inputBackgroundFocus: Qt.rgba(1, 1, 1, 0.10)

    // ── Dynamic color extraction (from original Pixie) ──
    property color extractedAccent: accentColor
    property bool uiReady: config.autoColor !== "true" || colorExtractor.processed

    Timer {
        id: colorDelay
        interval: 1000
        repeat: true
        running: backgroundImage.status === Image.Ready && !colorExtractor.processed && config.autoColor === "true"
        onTriggered: colorExtractor.requestPaint()
    }

    Canvas {
        id: colorExtractor
        width: 60; height: 60
        x: -100; y: -100
        z: -1
        renderTarget: Canvas.Image
        property bool processed: false
        property int retries: 0

        onPaint: {
            var ctx = getContext("2d");
            var res = 60;
            ctx.clearRect(0, 0, res, res);
            ctx.drawImage(backgroundImage, 0, 0, res, res);
            var imgData = ctx.getImageData(0, 0, res, res).data;

            if (!imgData || imgData.length === 0) return;

            var histogram = new Array(36).fill(0);
            var sampleColors = new Array(36).fill(null);
            var vibrantFound = false;

            var pixelSum = 0;
            for (var p = 0; p < imgData.length; p++) pixelSum += imgData[p];

            if (pixelSum === 0) {
                retries++;
                if (retries > 3) {
                    container.extractedAccent = "#D0D0D0";
                    processed = true;
                }
                return;
            }

            retries = 0;

            for (var i = 0; i < imgData.length; i += 4) {
                var r = imgData[i] / 255;
                var g = imgData[i+1] / 255;
                var b = imgData[i+2] / 255;
                var pCol = Qt.rgba(r, g, b, 1.0);

                if (pCol.hsvSaturation > 0.3 && pCol.hsvValue > 0.15) {
                    var h = pCol.hsvHue * 360;
                    if (h < 0) continue;

                    var bIdx = Math.floor(h / 10) % 36;
                    var weight = pCol.hsvSaturation * pCol.hsvValue;
                    histogram[bIdx] += weight;

                    if (!sampleColors[bIdx] || weight > (sampleColors[bIdx].hsvSaturation * sampleColors[bIdx].hsvValue)) {
                        sampleColors[bIdx] = pCol;
                    }
                    vibrantFound = true;
                }
            }

            if (!vibrantFound) {
                var totalBrightness = 0;
                var pixelCount = imgData.length / 4;
                for (var k = 0; k < imgData.length; k += 4) {
                    totalBrightness += (0.299 * imgData[k]/255 + 0.587 * imgData[k+1]/255 + 0.114 * imgData[k+2]/255);
                }
                var avgBrightness = totalBrightness / pixelCount;
                container.extractedAccent = avgBrightness < 0.5 ? "#D0D0D0" : "#404040";
                processed = true;
                return;
            }

            histogram[0] += histogram[35];
            var maxCount = -1;
            var winnerIdx = -1;
            for (var j = 0; j < 35; j++) {
                if (histogram[j] > maxCount) {
                    maxCount = histogram[j];
                    winnerIdx = j;
                }
            }

            if (winnerIdx !== -1 && sampleColors[winnerIdx]) {
                var finalColor = sampleColors[winnerIdx];
                var fh = finalColor.hsvHue;
                var fs = Math.max(0.35, Math.min(0.55, finalColor.hsvSaturation * 0.9));
                container.extractedAccent = Qt.hsva(fh, fs, 0.95, 1.0);
                processed = true;
            }
        }
    }

    Connections {
        target: backgroundImage
        function onStatusChanged() {
            if (backgroundImage.status === Image.Ready) {
                colorExtractor.processed = false;
                colorDelay.start();
            }
        }
    }

    // ── Fonts ──
    FontLoader { id: fontRegular; source: "assets/fonts/FlexRounded-R.ttf" }
    FontLoader { id: fontMedium; source: "assets/fonts/FlexRounded-M.ttf" }
    FontLoader { id: fontBold; source: "assets/fonts/FlexRounded-B.ttf" }
    FontLoader { id: iconFont; source: "assets/fonts/MaterialDesignIcons.ttf" }

    property var availableFonts: Qt.fontFamilies()
    property string activeFontRegular: (config.fontFamily && config.fontFamily.length > 0 && availableFonts.indexOf(config.fontFamily) >= 0) ? config.fontFamily : fontRegular.name
    property string activeFontBold: (config.fontFamily && config.fontFamily.length > 0 && availableFonts.indexOf(config.fontFamily) >= 0) ? config.fontFamily : fontBold.name

    // ══════════════════════════════════════════════════════════════
    // ██  BACKGROUND LAYER
    // ══════════════════════════════════════════════════════════════

    Image {
        id: backgroundImage
        source: config.background || "assets/background.jpg"
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        visible: true
    }

    // Background blur (Qt5-compatible using FastBlur)
    FastBlur {
        id: backgroundBlur
        anchors.fill: parent
        source: backgroundImage
        radius: loginState.visible ? 64 : 0
        opacity: loginState.visible ? 1.0 : 0.0
        cached: true

        Behavior on opacity { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }
        Behavior on radius { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }
    }

    // Dark overlay for contrast
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: loginState.visible ? 0.55 : 0.35
        Behavior on opacity { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }
    }

    // Subtle gradient overlay for depth
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.3) }
            GradientStop { position: 0.5; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.4) }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ██  TOP BAR - Power Controls
    // ══════════════════════════════════════════════════════════════

    PowerBar {
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 24
            rightMargin: 32
        }
        textColor: container.textColor
        accentColor: container.extractedAccent
        z: 100
        opacity: container.uiReady ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
    }

    // ══════════════════════════════════════════════════════════════
    // ██  KEYBOARD SHORTCUTS
    // ══════════════════════════════════════════════════════════════

    Shortcut {
        sequence: "Escape"
        enabled: loginState.visible
        onActivated: {
            loginState.visible = false;
            loginState.isError = false;
            passwordField.text = "";
            container.focus = true;
        }
    }

    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: loginState.visible
        onActivated: container.doLogin()
    }

    // ══════════════════════════════════════════════════════════════
    // ██  LOCK STATE - Clock Screen (before login)
    // ══════════════════════════════════════════════════════════════

    Item {
        id: lockState
        anchors.fill: parent
        visible: !loginState.visible
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 400 } }

        Clock {
            id: mainClock
            anchors.centerIn: parent
            accentColor: container.extractedAccent
            textColor: container.textColor
            fontFamily: container.activeFontRegular
            use24Hour: config.use24HourClock === "true"
            opacity: container.uiReady ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 300 } }
        }

        // Hint text
        Column {
            anchors {
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                bottomMargin: 80
            }
            spacing: 8

            // Subtle upward arrow
            Text {
                text: "⌃"
                color: container.subtextColor
                font.pixelSize: 24
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: 0.4

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.7; duration: 1500; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.4; duration: 1500; easing.type: Easing.InOutSine }
                }
            }

            Text {
                text: "Press any key or click to unlock"
                color: container.subtextColor
                font.pixelSize: 14
                font.family: activeFontRegular
                font.letterSpacing: 0.5
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: 0.5
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                loginState.visible = true;
                passwordField.forceActiveFocus();
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ██  LOGIN STATE - Glassmorphism Login Card
    // ══════════════════════════════════════════════════════════════

    Item {
        id: loginState
        anchors.fill: parent
        visible: false
        opacity: visible ? 1 : 0
        z: 10
        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

        onVisibleChanged: {
            if (visible) passwordField.forceActiveFocus();
        }

        property bool isError: false

        // Shake animation on failed login
        SequentialAnimation {
            id: shakeAnimation
            loops: 2
            PropertyAnimation { target: loginCard; property: "x"; from: (container.width - loginCard.width)/2; to: (container.width - loginCard.width)/2 - 12; duration: 50; easing.type: Easing.InOutQuad }
            PropertyAnimation { target: loginCard; property: "x"; from: (container.width - loginCard.width)/2 - 12; to: (container.width - loginCard.width)/2 + 12; duration: 50; easing.type: Easing.InOutQuad }
            PropertyAnimation { target: loginCard; property: "x"; from: (container.width - loginCard.width)/2 + 12; to: (container.width - loginCard.width)/2; duration: 50; easing.type: Easing.InOutQuad }
            onStopped: loginState.isError = false
        }

        // ── Small clock at top of login state ──
        Row {
            anchors {
                top: parent.top
                left: parent.left
                topMargin: 28
                leftMargin: 40
            }
            spacing: 12
            opacity: container.uiReady ? 0.8 : 0

            Text {
                id: miniTimeText
                text: {
                    var d = new Date();
                    var h = d.getHours();
                    var m = d.getMinutes();
                    if (config.use24HourClock !== "true") {
                        h = h % 12;
                        if (h === 0) h = 12;
                    }
                    return (h < 10 ? "0" + h : h) + ":" + (m < 10 ? "0" + m : m);
                }
                color: container.textColor
                font.pixelSize: 18
                font.family: activeFontRegular
                font.weight: Font.Medium
            }

            Rectangle {
                width: 1; height: 18
                color: container.glassBorder
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: Qt.formatDateTime(new Date(), "dddd, MMMM d")
                color: container.subtextColor
                font.pixelSize: 14
                font.family: activeFontRegular
                anchors.verticalCenter: parent.verticalCenter
            }

            Timer {
                interval: 10000
                running: loginState.visible
                repeat: true
                onTriggered: {
                    var d = new Date();
                    var h = d.getHours();
                    var m = d.getMinutes();
                    if (config.use24HourClock !== "true") {
                        h = h % 12;
                        if (h === 0) h = 12;
                    }
                    miniTimeText.text = (h < 10 ? "0" + h : h) + ":" + (m < 10 ? "0" + m : m);
                }
            }
        }

        // ══════════════════════════════════════════════
        // ██  THE GLASSMORPHISM LOGIN CARD
        // ══════════════════════════════════════════════

        Rectangle {
            id: loginCard
            width: 400
            height: cardContent.implicitHeight + 80
            x: (parent.width - width) / 2
            y: (parent.height - height) / 2
            radius: 28
            color: "transparent"

            Behavior on height { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad } }
            Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }

            // Glass background
            Rectangle {
                id: glassBase
                anchors.fill: parent
                radius: parent.radius
                color: loginState.isError
                    ? Qt.rgba(0.3, 0.08, 0.08, 0.7)
                    : container.glassBackground
                border.width: 1
                border.color: loginState.isError
                    ? Qt.rgba(0.8, 0.2, 0.2, 0.3)
                    : container.glassBorder

                Behavior on color { ColorAnimation { duration: 300 } }
                Behavior on border.color { ColorAnimation { duration: 300 } }
            }

            // Top highlight (glass light refraction effect)
            Rectangle {
                width: parent.width - 2
                height: 1
                x: 1; y: 1
                radius: parent.radius
                color: Qt.rgba(1, 1, 1, 0.12)
            }

            // Inner glow gradient
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.04) }
                    GradientStop { position: 0.15; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.1) }
                }
            }

            // ── Card Content ──
            ColumnLayout {
                id: cardContent
                anchors {
                    fill: parent
                    topMargin: 40
                    bottomMargin: 40
                    leftMargin: 36
                    rightMargin: 36
                }
                spacing: 12

                // ── Avatar ──
                Item {
                    Layout.preferredWidth: 96
                    Layout.preferredHeight: 96
                    Layout.alignment: Qt.AlignHCenter

                    // Glow ring behind avatar
                    Rectangle {
                        anchors.centerIn: parent
                        width: 100; height: 100
                        radius: 50
                        color: "transparent"
                        border.width: 2
                        border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.3)
                    }

                    // Fallback avatar (letter)
                    Rectangle {
                        id: avatarFallback
                        anchors.fill: parent
                        radius: width / 2
                        color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.15)
                        border.width: 1
                        border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.3)
                        visible: avatar.status !== Image.Ready

                        Text {
                            anchors.centerIn: parent
                            text: {
                                var n = "";
                                if (typeof userModel !== "undefined" && userModel.count > 0) {
                                    var d = userModel.data(userModel.index(container.userIndex, 0), Qt.DisplayRole);
                                    var nr = userModel.data(userModel.index(container.userIndex, 0), Qt.UserRole + 1);
                                    n = d ? d.toString() : (nr ? nr.toString() : "U");
                                } else {
                                    n = sddm.lastUser ? sddm.lastUser : "U";
                                }
                                return n.charAt(0).toUpperCase();
                            }
                            color: container.extractedAccent
                            font.pixelSize: 36
                            font.family: activeFontBold
                            font.weight: Font.Bold
                        }
                    }

                    // Circular avatar using Canvas clip
                    Canvas {
                        id: avatarCanvas
                        anchors.fill: parent
                        visible: avatar.status === Image.Ready

                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.reset();
                            ctx.beginPath();
                            ctx.arc(width/2, height/2, width/2, 0, 2 * Math.PI);
                            ctx.closePath();
                            ctx.clip();
                            ctx.drawImage(avatar, 0, 0, width, height);
                        }

                        Timer {
                            id: repaintTimer
                            interval: 500
                            onTriggered: avatarCanvas.requestPaint()
                        }

                        Image {
                            id: avatar
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            visible: false

                            Component.onCompleted: {
                                var s = Qt.resolvedUrl("assets/avatar.jpg");
                                if (typeof userModel !== "undefined" && userModel.count > 0) {
                                    var icon = userModel.data(userModel.index(container.userIndex, 0), Qt.UserRole + 3);
                                    if (icon && icon.toString().match(/\.(jpg|jpeg|png|bmp|webp|svg)$/i)) {
                                        s = icon.toString();
                                    }
                                }
                                source = s;
                            }

                            onStatusChanged: {
                                if (status === Image.Ready) {
                                    repaintTimer.start();
                                }
                            }
                        }
                    }
                }

                // ── Username ──
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: userNameLabel.width + 32
                    Layout.preferredHeight: 40
                    Layout.topMargin: 4

                    Rectangle {
                        anchors.fill: parent
                        color: Qt.rgba(1, 1, 1, 0.06)
                        radius: 20
                        opacity: userClickArea.pressed ? 1 : (userHover.containsMouse ? 0.8 : 0)
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    Text {
                        id: userNameLabel
                        anchors.centerIn: parent
                        text: {
                            if (typeof userModel !== "undefined" && userModel.count > 0) {
                                var idx = container.userIndex;
                                var modelIdx = userModel.index(idx, 0);
                                var display = userModel.data(modelIdx, Qt.DisplayRole);
                                var edit = userModel.data(modelIdx, Qt.EditRole);
                                var nr = userModel.data(modelIdx, Qt.UserRole + 1);
                                var realName = userModel.data(modelIdx, Qt.UserRole + 2);
                                var finalName = display ? display.toString() : (realName ? realName.toString() : (nr ? nr.toString() : (edit ? edit.toString() : "User")));
                                return cleanName(finalName) + (userModel.count > 1 ? " ▾" : "");
                            }
                            return cleanName(sddm.lastUser ? sddm.lastUser : "User");
                        }
                        color: container.textColor
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        font.family: activeFontRegular
                        font.letterSpacing: 0.3
                    }

                    MouseArea {
                        id: userClickArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: userPopup.open()
                    }

                    MouseArea {
                        id: userHover
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                    }

                    scale: userClickArea.pressed ? 0.97 : 1.0
                    Behavior on scale { NumberAnimation { duration: 100 } }
                }

                // ── Session Pill ──
                Rectangle {
                    id: sessionPill
                    visible: typeof sessionModel !== "undefined" && sessionModel.count > 1
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: sessionRow.width + 28
                    Layout.preferredHeight: 32
                    color: (sessionClickArea.pressed || sessionPopup.opened)
                        ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.15)
                        : container.inputBackground
                    radius: 16
                    border.width: 1
                    border.color: (sessionClickArea.pressed || sessionPopup.opened)
                        ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.4)
                        : container.glassBorder

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    scale: sessionClickArea.pressed ? 0.97 : 1.0
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    RowLayout {
                        id: sessionRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "󰟀"
                            color: container.extractedAccent
                            font.pixelSize: 14
                            font.family: iconFont.name
                        }
                        Text {
                            text: {
                                if (typeof sessionModel !== "undefined" && sessionModel.count > 0) {
                                    var idx = container.sessionIndex;
                                    var modelIdx = sessionModel.index(idx, 0);
                                    var n = sessionModel.data(modelIdx, Qt.UserRole + 4);
                                    var f = sessionModel.data(modelIdx, Qt.UserRole + 2);
                                    var d = sessionModel.data(modelIdx, Qt.DisplayRole);
                                    var finalName = n ? n.toString() : (f ? f.toString() : (d ? d.toString() : "Session " + (idx + 1)));
                                    return cleanName(finalName) + (sessionModel.count > 1 ? " ▾" : "");
                                }
                                return "Session";
                            }
                            color: container.subtextColor
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            font.family: activeFontRegular
                        }
                    }

                    MouseArea {
                        id: sessionClickArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sessionPopup.open()
                    }
                }

                // ── Spacer ──
                Item { Layout.preferredHeight: 12 }

                // ── Password Field ──
                TextField {
                    id: passwordField
                    echoMode: TextInput.Password
                    Layout.fillWidth: true
                    Layout.preferredHeight: 52
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 16
                    font.family: activeFontRegular
                    font.letterSpacing: 2
                    color: container.textColor
                    focus: loginState.visible
                    enabled: !container.isLoggingIn
                    leftPadding: 20
                    rightPadding: 20

                    background: Rectangle {
                        radius: 16
                        color: parent.activeFocus ? container.inputBackgroundFocus : container.inputBackground
                        border.width: parent.activeFocus ? 2 : 1
                        border.color: parent.activeFocus
                            ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.6)
                            : container.glassBorder
                        opacity: parent.enabled ? 1.0 : 0.5

                        Behavior on color { ColorAnimation { duration: 200 } }
                        Behavior on border.color { ColorAnimation { duration: 200 } }
                        Behavior on border.width { NumberAnimation { duration: 200 } }
                    }

                    // Custom placeholder
                    Text {
                        text: "Enter Password"
                        color: container.subtextColor
                        font.pixelSize: 14
                        font.family: activeFontRegular
                        font.letterSpacing: 0.5
                        visible: !parent.text
                        anchors.centerIn: parent
                        opacity: 0.6
                    }

                    onAccepted: container.doLogin()
                }

                // ── Num Lock indicator ──
                Text {
                    id: numLockIndicator
                    text: "⚠ Num Lock is on"
                    color: "#FFAA44"
                    font.pixelSize: 12
                    font.family: activeFontRegular
                    font.weight: Font.Medium
                    Layout.alignment: Qt.AlignHCenter
                    visible: {
                        if (typeof keyboard !== "undefined" && typeof keyboard.numLock !== "undefined") return keyboard.numLock;
                        return false;
                    }
                    opacity: visible ? 0.8 : 0
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }

                // ── Login Button ──
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 48
                    Layout.topMargin: 8

                    Rectangle {
                        id: loginButtonBg
                        anchors.fill: parent
                        radius: 24
                        color: container.isLoggingIn
                            ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.3)
                            : Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, loginBtnArea.containsMouse ? 0.9 : 0.75)
                        border.width: 1
                        border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.4)

                        Behavior on color { ColorAnimation { duration: 200 } }

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: container.isLoggingIn ? "Signing in..." : "Sign In"
                                color: container.isLoggingIn ? container.subtextColor : "#FFFFFF"
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                font.family: activeFontRegular
                                font.letterSpacing: 0.5
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                visible: !container.isLoggingIn
                                text: "→"
                                color: "#FFFFFF"
                                font.pixelSize: 18
                                anchors.verticalCenter: parent.verticalCenter
                                opacity: 0.8
                            }
                        }
                    }

                    scale: loginBtnArea.pressed ? 0.96 : 1.0
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    MouseArea {
                        id: loginBtnArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        enabled: !container.isLoggingIn
                        onClicked: container.doLogin()
                    }
                }

                // Bottom spacer
                Item { Layout.fillHeight: true }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ██  KEY PRESS HANDLER
    // ══════════════════════════════════════════════════════════════

    Keys.onPressed: function(event) {
        if (!loginState.visible) {
            loginState.visible = true;
            passwordField.forceActiveFocus();
            event.accepted = true;
        }
    }

    // ══════════════════════════════════════════════════════════════
    // ██  POPUPS - User & Session Selection
    // ══════════════════════════════════════════════════════════════

    Popup {
        id: userPopup
        width: 280
        height: (typeof userModel !== "undefined") ? Math.min(320, userModel.count * 52 + 24) : 100
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2 - 40
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        onOpened: userList.forceActiveFocus()

        background: Rectangle {
            color: Qt.rgba(0.08, 0.1, 0.14, 0.92)
            radius: 20
            border.color: container.glassBorder
            border.width: 1

            // Top highlight
            Rectangle {
                width: parent.width - 2
                height: 1
                x: 1; y: 1
                radius: parent.radius
                color: Qt.rgba(1, 1, 1, 0.08)
            }
        }

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale"; from: 0.95; to: 1; duration: 200; easing.type: Easing.OutCubic }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
        }

        ListView {
            id: userList
            anchors.fill: parent
            anchors.margins: 12
            model: (typeof userModel !== "undefined") ? userModel : null
            spacing: 4
            clip: true
            focus: true
            currentIndex: container.userIndex
            highlightFollowsCurrentItem: true

            delegate: ItemDelegate {
                width: parent ? parent.width : 256
                height: 44
                property bool isCurrent: index === userList.currentIndex

                background: Rectangle {
                    color: isCurrent
                        ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.15)
                        : (hovered ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                    radius: 12
                    border.width: isCurrent ? 1 : 0
                    border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.3)

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        Layout.alignment: Qt.AlignVCenter
                        color: isCurrent
                            ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.2)
                            : Qt.rgba(1, 1, 1, 0.06)
                        radius: 15
                        border.width: isCurrent ? 1 : 0
                        border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.4)

                        Text {
                            anchors.centerIn: parent
                            text: {
                                var mIdx = userModel.index(index, 0);
                                var d = userModel.data(mIdx, Qt.DisplayRole);
                                var n_r = userModel.data(mIdx, Qt.UserRole + 1);
                                var finalVal = d ? d.toString() : (n_r ? n_r.toString() : "U");
                                return finalVal.charAt(0).toUpperCase();
                            }
                            color: isCurrent ? container.extractedAccent : container.subtextColor
                            font.pixelSize: 12
                            font.family: activeFontBold
                            font.weight: Font.Bold
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: {
                            var mIdx = userModel.index(index, 0);
                            var d = userModel.data(mIdx, Qt.DisplayRole);
                            var n_r = userModel.data(mIdx, Qt.UserRole + 1);
                            var r = userModel.data(mIdx, Qt.UserRole + 2);
                            var e = userModel.data(mIdx, Qt.EditRole);
                            return cleanName(d ? d : (r ? r : (n_r ? n_r : e)));
                        }
                        color: isCurrent ? container.textColor : container.subtextColor
                        font.pixelSize: 14
                        font.family: activeFontRegular
                        elide: Text.ElideRight

                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    // Check mark for current
                    Text {
                        visible: isCurrent
                        text: "✓"
                        color: container.extractedAccent
                        font.pixelSize: 14
                    }
                }

                onClicked: {
                    container.userIndex = index;
                    userPopup.close();
                }
            }

            Keys.onDownPressed: incrementCurrentIndex()
            Keys.onUpPressed: decrementCurrentIndex()
            Keys.onReturnPressed: { container.userIndex = currentIndex; userPopup.close(); }
            Keys.onEnterPressed: { container.userIndex = currentIndex; userPopup.close(); }
        }
    }

    Popup {
        id: sessionPopup
        width: 280
        height: (typeof sessionModel !== "undefined") ? Math.min(280, sessionModel.count * 52 + 24) : 100
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2 + 60
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        onOpened: sessionList.forceActiveFocus()

        background: Rectangle {
            color: Qt.rgba(0.08, 0.1, 0.14, 0.92)
            radius: 20
            border.color: container.glassBorder
            border.width: 1

            Rectangle {
                width: parent.width - 2
                height: 1
                x: 1; y: 1
                radius: parent.radius
                color: Qt.rgba(1, 1, 1, 0.08)
            }
        }

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale"; from: 0.95; to: 1; duration: 200; easing.type: Easing.OutCubic }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
        }

        ListView {
            id: sessionList
            anchors.fill: parent
            anchors.margins: 12
            model: (typeof sessionModel !== "undefined") ? sessionModel : null
            spacing: 4
            clip: true
            focus: true
            currentIndex: container.sessionIndex
            highlightFollowsCurrentItem: true

            delegate: ItemDelegate {
                width: parent ? parent.width : 256
                height: 44
                property bool isCurrent: index === sessionList.currentIndex

                background: Rectangle {
                    color: isCurrent
                        ? Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.15)
                        : (hovered ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                    radius: 12
                    border.width: isCurrent ? 1 : 0
                    border.color: Qt.rgba(container.extractedAccent.r, container.extractedAccent.g, container.extractedAccent.b, 0.3)

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        text: "󰟀"
                        color: isCurrent ? container.extractedAccent : container.subtextColor
                        font.pixelSize: 16
                        font.family: iconFont.name
                    }

                    Text {
                        Layout.fillWidth: true
                        text: {
                            var n_val = sessionModel.data(sessionModel.index(index, 0), Qt.UserRole + 4);
                            var f_val = sessionModel.data(sessionModel.index(index, 0), Qt.UserRole + 2);
                            return cleanName(n_val ? n_val : f_val);
                        }
                        color: isCurrent ? container.textColor : container.subtextColor
                        font.pixelSize: 14
                        font.family: activeFontRegular
                        elide: Text.ElideRight

                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    Text {
                        visible: isCurrent
                        text: "✓"
                        color: container.extractedAccent
                        font.pixelSize: 14
                    }
                }

                onClicked: {
                    container.sessionIndex = index;
                    sessionPopup.close();
                }
            }

            Keys.onDownPressed: incrementCurrentIndex()
            Keys.onUpPressed: decrementCurrentIndex()
            Keys.onReturnPressed: { container.sessionIndex = currentIndex; sessionPopup.close(); }
            Keys.onEnterPressed: { container.sessionIndex = currentIndex; sessionPopup.close(); }
        }
    }
}
