import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: config.ScreenWidth || Screen.width
    height: config.ScreenHeight || Screen.height
    color: config.BackgroundColor || "#060810"

    property string accentColor: config.AccentColor || "#00D4FF"
    property string foregroundColor: config.ForegroundColor || "#F5F8FF"
    property string secondaryColor: config.SecondaryColor || "#AFB6C8"
    property string mutedColor: "#788096"
    property string inputBgColor: config.InputBackgroundColor || "#121626"
    property string inputBorderColor: config.InputBorderColor || "#ffffff1a"
    property string inputFocusBorder: config.InputFocusBorderColor || "#00D4FF66"
    property string buttonColor: config.ButtonColor || "#182036"
    property string errorColor: config.ErrorColor || "#EB4048"
    property int formWidth: parseInt(config.FormWidth) || 380
    property int formRadius: parseInt(config.FormRadius) || 14
    property int inputRadius: parseInt(config.InputRadius) || 10
    property int buttonRadius: parseInt(config.ButtonRadius) || 10
    property bool isLoggingIn: false
    property bool showPassword: false

    function attemptLogin() {
        if (isLoggingIn || passwordInput.text.length === 0) {
            if (passwordInput.text.length === 0) {
                errorMessage.text = "Please enter your password."
                shakeAnim.restart()
                passwordInput.forceActiveFocus()
            }
            return
        }
        errorMessage.text = ""
        isLoggingIn = true
        sddm.login(userList.currentText, passwordInput.text, sessionList.currentIndex)
    }

    // Wallpaper background
    Image {
        id: backgroundImage
        anchors.fill: parent
        source: config.Background || ""
        fillMode: Image.PreserveAspectCrop
        visible: source !== ""
        smooth: true
    }

    // Deep-space scrim overlay for contrast & readability
    Rectangle {
        anchors.fill: parent
        color: "#060810"
        opacity: 0.48
    }

    // Clock display (top area)
    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: Math.round(parent.height * 0.11)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Text {
            id: clockText
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            font.family: config.FontFamily || "Inter"
            font.pixelSize: parseInt(config.HeaderFontSize) || 52
            font.weight: Font.Light
            font.letterSpacing: -1.5
            color: root.foregroundColor
            renderType: Text.NativeRendering

            Timer {
                interval: 5000
                running: true
                repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }

        Text {
            id: dateText
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            font.family: config.FontFamily || "Inter"
            font.pixelSize: 15
            font.weight: Font.Normal
            font.letterSpacing: 0.3
            color: root.secondaryColor
            renderType: Text.NativeRendering

            Timer {
                interval: 60000
                running: true
                repeat: true
                onTriggered: dateText.text = Qt.formatDate(new Date(), "dddd, MMMM d")
            }
        }
    }

    // Login form card
    Rectangle {
        id: loginForm
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 0
        width: root.formWidth
        height: formLayout.implicitHeight + 56
        radius: root.formRadius
        color: Qt.rgba(10 / 255, 13 / 255, 22 / 255, 0.84)
        border.color: root.inputBorderColor
        border.width: 1

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: loginForm; property: "anchors.horizontalCenterOffset"; to: -8; duration: 55; easing.type: Easing.OutQuad }
            NumberAnimation { target: loginForm; property: "anchors.horizontalCenterOffset"; to: 8; duration: 75; easing.type: Easing.InOutQuad }
            NumberAnimation { target: loginForm; property: "anchors.horizontalCenterOffset"; to: -5; duration: 65; easing.type: Easing.InOutQuad }
            NumberAnimation { target: loginForm; property: "anchors.horizontalCenterOffset"; to: 0; duration: 55; easing.type: Easing.OutQuad }
        }

        ColumnLayout {
            id: formLayout
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            // User avatar
            Rectangle {
                id: avatarFrame
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 72
                Layout.preferredHeight: 72
                radius: 36
                color: root.inputBgColor
                border.color: Qt.rgba(0, 212 / 255, 1, 0.35)
                border.width: 2
                clip: true
                visible: avatarImage.status === Image.Ready && (config.ShowUserImage === "true")

                Image {
                    id: avatarImage
                    anchors.fill: parent
                    anchors.margins: 2
                    source: userModel.data(userModel.index(userList.currentIndex, 0), Qt.UserRole + 4) || ""
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            // Username selector
            ComboBox {
                id: userList
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex
                KeyNavigation.tab: passwordInput
                KeyNavigation.backtab: shutdownButton

                background: Rectangle {
                    radius: root.inputRadius
                    color: root.inputBgColor
                    border.color: userList.activeFocus ? root.accentColor : (userList.hovered ? "#ffffff2e" : root.inputBorderColor)
                    border.width: 1
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                indicator: Canvas {
                    x: userList.width - width - 14
                    y: userList.topPadding + (userList.availableHeight - height) / 2
                    width: 12
                    height: 8
                    contextType: "2d"
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.secondaryColor
                        ctx.lineWidth = 1.6
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(2, 2)
                        ctx.lineTo(6, 6)
                        ctx.lineTo(10, 2)
                        ctx.stroke()
                    }
                }

                contentItem: Text {
                    leftPadding: 14
                    rightPadding: 34
                    text: userList.displayText
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: parseInt(config.FontSize) || 14
                    font.weight: Font.Medium
                    color: root.foregroundColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                delegate: ItemDelegate {
                    width: userList.width
                    height: 38
                    highlighted: userList.highlightedIndex === index
                    contentItem: Text {
                        text: model.name
                        font.family: config.FontFamily || "Inter"
                        font.pixelSize: 13
                        color: highlighted ? root.accentColor : root.foregroundColor
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                    background: Rectangle {
                        color: highlighted ? Qt.rgba(0, 212 / 255, 1, 0.14) : "transparent"
                        radius: 6
                    }
                }

                popup: Popup {
                    y: userList.height + 4
                    width: userList.width
                    implicitHeight: contentItem.implicitHeight + 8
                    padding: 4
                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: userList.popup.visible ? userList.delegateModel : null
                        currentIndex: userList.highlightedIndex
                    }
                    background: Rectangle {
                        color: "#121626"
                        border.color: root.inputBorderColor
                        border.width: 1
                        radius: root.inputRadius
                    }
                }

                onActivated: {
                    passwordInput.text = ""
                    errorMessage.text = ""
                    passwordInput.forceActiveFocus()
                }
            }

            // Password field
            TextField {
                id: passwordInput
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                placeholderText: "Password"
                echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                font.family: config.FontFamily || "Inter"
                font.pixelSize: parseInt(config.FontSize) || 14
                color: root.foregroundColor
                placeholderTextColor: root.mutedColor
                selectionColor: "#144B82"
                selectedTextColor: root.foregroundColor
                leftPadding: 14
                rightPadding: 42
                enabled: !root.isLoggingIn
                KeyNavigation.tab: loginButton
                KeyNavigation.backtab: userList

                background: Rectangle {
                    radius: root.inputRadius
                    color: root.inputBgColor
                    border.color: passwordInput.activeFocus ? root.accentColor : (passwordInput.hovered ? "#ffffff2e" : root.inputBorderColor)
                    border.width: 1

                    Behavior on border.color {
                        ColorAnimation { duration: 150 }
                    }
                }

                // Show/hide password toggle
                Button {
                    id: togglePasswordBtn
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    height: 30
                    focusPolicy: Qt.NoFocus
                    onClicked: {
                        root.showPassword = !root.showPassword
                        eyeCanvas.requestPaint()
                    }

                    background: Rectangle {
                        radius: 6
                        color: togglePasswordBtn.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                    }

                    contentItem: Canvas {
                        id: eyeCanvas
                        contextType: "2d"
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = root.showPassword ? root.accentColor : root.secondaryColor
                            ctx.lineWidth = 1.5
                            ctx.lineCap = "round"
                            ctx.beginPath()
                            ctx.moveTo(4, 15)
                            ctx.quadraticCurveTo(15, 6, 26, 15)
                            ctx.quadraticCurveTo(15, 24, 4, 15)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(15, 15, 3, 0, Math.PI * 2)
                            ctx.stroke()
                            if (root.showPassword) {
                                ctx.beginPath()
                                ctx.moveTo(6, 23)
                                ctx.lineTo(24, 7)
                                ctx.stroke()
                            }
                        }
                    }

                    ToolTip.text: root.showPassword ? "Hide password" : "Show password"
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                }

                onAccepted: root.attemptLogin()
                onTextChanged: {
                    if (errorMessage.text !== "") errorMessage.text = ""
                }
                Keys.onEscapePressed: {
                    passwordInput.text = ""
                    errorMessage.text = ""
                }
            }

            // Caps Lock indicator
            Text {
                id: capsLockWarning
                Layout.alignment: Qt.AlignHCenter
                text: "Caps Lock is on"
                font.family: config.FontFamily || "Inter"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#FFAC2D"
                visible: typeof keyboard !== "undefined" && keyboard.capsLock === true
                renderType: Text.NativeRendering
            }

            // Error message
            Text {
                id: errorMessage
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: ""
                font.family: config.FontFamily || "Inter"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.errorColor
                visible: text !== ""
                renderType: Text.NativeRendering
            }

            // Login button
            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                text: root.isLoggingIn ? "Signing in…" : "Sign In"
                enabled: !root.isLoggingIn
                KeyNavigation.tab: sessionList
                KeyNavigation.backtab: passwordInput

                contentItem: Text {
                    text: loginButton.text
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: parseInt(config.FontSize) || 14
                    font.weight: Font.DemiBold
                    color: root.foregroundColor
                    opacity: loginButton.enabled ? 1.0 : 0.7
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                background: Rectangle {
                    radius: root.buttonRadius
                    color: loginButton.down ? Qt.rgba(0, 212 / 255, 1, 0.34)
                         : (loginButton.hovered ? Qt.rgba(0, 212 / 255, 1, 0.22) : root.buttonColor)
                    border.color: (loginButton.activeFocus || loginButton.hovered) ? root.accentColor : "#ffffff14"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                onClicked: root.attemptLogin()
            }

            // Session selector
            ComboBox {
                id: sessionList
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex
                KeyNavigation.tab: suspendButton
                KeyNavigation.backtab: loginButton

                background: Rectangle {
                    radius: root.inputRadius
                    color: "transparent"
                    border.color: sessionList.activeFocus ? root.accentColor : (sessionList.hovered ? "#ffffff2e" : root.inputBorderColor)
                    border.width: 1
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                indicator: Canvas {
                    x: sessionList.width - width - 12
                    y: sessionList.topPadding + (sessionList.availableHeight - height) / 2
                    width: 10
                    height: 6
                    contextType: "2d"
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.secondaryColor
                        ctx.lineWidth = 1.4
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(1.5, 1.5)
                        ctx.lineTo(5, 4.5)
                        ctx.lineTo(8.5, 1.5)
                        ctx.stroke()
                    }
                }

                contentItem: Text {
                    leftPadding: 14
                    rightPadding: 30
                    text: "Session: " + sessionList.displayText
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: 12
                    color: root.secondaryColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                delegate: ItemDelegate {
                    width: sessionList.width
                    height: 34
                    highlighted: sessionList.highlightedIndex === index
                    contentItem: Text {
                        text: model.name
                        font.family: config.FontFamily || "Inter"
                        font.pixelSize: 12
                        color: highlighted ? root.accentColor : root.foregroundColor
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                    background: Rectangle {
                        color: highlighted ? Qt.rgba(0, 212 / 255, 1, 0.14) : "transparent"
                        radius: 6
                    }
                }

                popup: Popup {
                    y: sessionList.height + 4
                    width: sessionList.width
                    implicitHeight: contentItem.implicitHeight + 8
                    padding: 4
                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: sessionList.popup.visible ? sessionList.delegateModel : null
                        currentIndex: sessionList.highlightedIndex
                    }
                    background: Rectangle {
                        color: "#121626"
                        border.color: root.inputBorderColor
                        border.width: 1
                        radius: root.inputRadius
                    }
                }
            }
        }
    }

    // Power actions (bottom right)
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 24
        spacing: 10

        // Suspend
        Button {
            id: suspendButton
            width: 40
            height: 40
            visible: sddm.canSuspend
            KeyNavigation.tab: restartButton
            KeyNavigation.backtab: sessionList

            contentItem: Canvas {
                contextType: "2d"
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = suspendButton.hovered ? root.accentColor : root.secondaryColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(20, 20, 7, 0.4, Math.PI * 1.6, false)
                    ctx.stroke()
                }
            }

            background: Rectangle {
                radius: 20
                color: suspendButton.hovered ? Qt.rgba(0, 212 / 255, 1, 0.12) : Qt.rgba(18 / 255, 22 / 255, 38 / 255, 0.72)
                border.color: suspendButton.activeFocus ? root.accentColor : (suspendButton.hovered ? "#00D4FF55" : root.inputBorderColor)
                border.width: 1
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            onHoveredChanged: contentItem.requestPaint()
            onClicked: sddm.suspend()
            ToolTip.text: "Suspend"
            ToolTip.visible: hovered
            ToolTip.delay: 300
        }

        // Restart
        Button {
            id: restartButton
            width: 40
            height: 40
            visible: sddm.canReboot
            KeyNavigation.tab: shutdownButton
            KeyNavigation.backtab: suspendButton

            contentItem: Canvas {
                contextType: "2d"
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = restartButton.hovered ? root.accentColor : root.secondaryColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.arc(20, 20, 7, -Math.PI * 0.25, Math.PI * 1.4, false)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(23, 13)
                    ctx.lineTo(26, 15.5)
                    ctx.lineTo(22.5, 17.5)
                    ctx.stroke()
                }
            }

            background: Rectangle {
                radius: 20
                color: restartButton.hovered ? Qt.rgba(0, 212 / 255, 1, 0.12) : Qt.rgba(18 / 255, 22 / 255, 38 / 255, 0.72)
                border.color: restartButton.activeFocus ? root.accentColor : (restartButton.hovered ? "#00D4FF55" : root.inputBorderColor)
                border.width: 1
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            onHoveredChanged: contentItem.requestPaint()
            onClicked: sddm.reboot()
            ToolTip.text: "Restart"
            ToolTip.visible: hovered
            ToolTip.delay: 300
        }

        // Shut Down
        Button {
            id: shutdownButton
            width: 40
            height: 40
            visible: sddm.canPowerOff
            KeyNavigation.tab: userList
            KeyNavigation.backtab: restartButton

            contentItem: Canvas {
                contextType: "2d"
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = shutdownButton.hovered ? root.errorColor : root.secondaryColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(20, 21, 7, -Math.PI * 0.3, Math.PI * 1.3, false)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(20, 12.5)
                    ctx.lineTo(20, 19.5)
                    ctx.stroke()
                }
            }

            background: Rectangle {
                radius: 20
                color: shutdownButton.hovered ? Qt.rgba(235 / 255, 64 / 255, 72 / 255, 0.16) : Qt.rgba(18 / 255, 22 / 255, 38 / 255, 0.72)
                border.color: shutdownButton.activeFocus ? root.accentColor : (shutdownButton.hovered ? "#EB404866" : root.inputBorderColor)
                border.width: 1
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            onHoveredChanged: contentItem.requestPaint()
            onClicked: sddm.powerOff()
            ToolTip.text: "Shut Down"
            ToolTip.visible: hovered
            ToolTip.delay: 300
        }
    }

    // Connection handler
    Connections {
        target: sddm
        function onLoginFailed() {
            root.isLoggingIn = false
            errorMessage.text = "Incorrect password. Please try again."
            passwordInput.text = ""
            shakeAnim.restart()
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.isLoggingIn = false
            errorMessage.text = ""
        }
    }

    // Focus password on load
    Component.onCompleted: {
        passwordInput.forceActiveFocus()
    }
}
