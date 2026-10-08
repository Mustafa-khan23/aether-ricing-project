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
    property string inputBgColor: config.InputBackgroundColor || "#121626"
    property string inputBorderColor: config.InputBorderColor || "#ffffff1a"
    property string inputFocusBorder: config.InputFocusBorderColor || "#00D4FF66"
    property string buttonColor: config.ButtonColor || "#182036"
    property string errorColor: config.ErrorColor || "#EB4048"
    property int formWidth: parseInt(config.FormWidth) || 380
    property int formRadius: parseInt(config.FormRadius) || 14
    property int inputRadius: parseInt(config.InputRadius) || 10
    property int buttonRadius: parseInt(config.ButtonRadius) || 10
    property int blurRadius: parseInt(config.BlurRadius) || 40

    // Wallpaper background
    Image {
        id: backgroundImage
        anchors.fill: parent
        source: config.Background || ""
        fillMode: Image.PreserveAspectCrop
        visible: source !== ""
        smooth: true
    }

    // Dark overlay for readability
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.45
    }

    // Clock display (top area)
    ColumnLayout {
        anchors.top: parent.top
        anchors.topMargin: Math.round(parent.height * 0.12)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            font.family: config.FontFamily || "Inter"
            font.pixelSize: parseInt(config.HeaderFontSize) || 48
            font.weight: Font.Light
            color: root.foregroundColor
            renderType: Text.NativeRendering

            Timer {
                interval: 30000
                running: true
                repeat: true
                onTriggered: parent.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            font.family: config.FontFamily || "Inter"
            font.pixelSize: 16
            font.weight: Font.Normal
            color: root.secondaryColor
            renderType: Text.NativeRendering

            Timer {
                interval: 60000
                running: true
                repeat: true
                onTriggered: parent.text = Qt.formatDate(new Date(), "dddd, MMMM d")
            }
        }
    }

    // Login form
    Rectangle {
        id: loginForm
        anchors.centerIn: parent
        width: root.formWidth
        height: formLayout.implicitHeight + 48
        radius: root.formRadius
        color: Qt.rgba(10/255, 13/255, 22/255, 0.82)
        border.color: root.inputBorderColor
        border.width: 1

        ColumnLayout {
            id: formLayout
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            // User avatar
            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 72
                Layout.preferredHeight: 72
                source: userModel.data(userModel.index(userList.currentIndex, 0), Qt.UserRole + 4) || ""
                fillMode: Image.PreserveAspectCrop
                visible: source !== "" && (config.ShowUserImage === "true")
                smooth: true
                layer.enabled: true
            }

            // Username selector
            ComboBox {
                id: userList
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex

                background: Rectangle {
                    radius: root.inputRadius
                    color: root.inputBgColor
                    border.color: userList.activeFocus ? root.inputFocusBorder : root.inputBorderColor
                    border.width: 1
                }

                contentItem: Text {
                    leftPadding: 14
                    text: userList.displayText
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: parseInt(config.FontSize) || 14
                    color: root.foregroundColor
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                onActivated: passwordInput.text = ""
            }

            // Password field
            TextField {
                id: passwordInput
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                placeholderText: "Password"
                echoMode: TextInput.Password
                font.family: config.FontFamily || "Inter"
                font.pixelSize: parseInt(config.FontSize) || 14
                color: root.foregroundColor
                leftPadding: 14

                background: Rectangle {
                    radius: root.inputRadius
                    color: root.inputBgColor
                    border.color: passwordInput.activeFocus ? root.inputFocusBorder : root.inputBorderColor
                    border.width: 1

                    Behavior on border.color {
                        ColorAnimation { duration: 200 }
                    }
                }

                placeholderTextColor: root.secondaryColor

                onAccepted: sddm.login(userList.currentText, passwordInput.text, sessionList.currentIndex)

                Keys.onEscapePressed: passwordInput.text = ""
            }

            // Error message
            Text {
                id: errorMessage
                Layout.alignment: Qt.AlignHCenter
                text: ""
                font.family: config.FontFamily || "Inter"
                font.pixelSize: 12
                color: root.errorColor
                visible: text !== ""
                renderType: Text.NativeRendering
            }

            // Login button
            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                text: "Sign In"

                contentItem: Text {
                    text: loginButton.text
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: parseInt(config.FontSize) || 14
                    font.weight: Font.Medium
                    color: root.foregroundColor
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                background: Rectangle {
                    radius: root.buttonRadius
                    color: loginButton.hovered ? Qt.rgba(0, 212/255, 1, 0.25) : root.buttonColor
                    border.color: loginButton.hovered ? root.accentColor : "transparent"
                    border.width: 1

                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                }

                onClicked: sddm.login(userList.currentText, passwordInput.text, sessionList.currentIndex)
            }

            // Session selector
            ComboBox {
                id: sessionList
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex

                background: Rectangle {
                    radius: root.inputRadius
                    color: "transparent"
                    border.color: root.inputBorderColor
                    border.width: 1
                }

                contentItem: Text {
                    leftPadding: 14
                    text: "Session: " + sessionList.displayText
                    font.family: config.FontFamily || "Inter"
                    font.pixelSize: 12
                    color: root.secondaryColor
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    // Power buttons (bottom right)
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 24
        spacing: 12

        // Suspend
        Button {
            id: suspendButton
            width: 40
            height: 40
            visible: sddm.canSuspend

            contentItem: Text {
                text: "⏾"
                font.pixelSize: 18
                color: root.secondaryColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: 20
                color: suspendButton.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
            }

            onClicked: sddm.suspend()
            ToolTip.text: "Suspend"
            ToolTip.visible: hovered
        }

        // Restart
        Button {
            id: restartButton
            width: 40
            height: 40
            visible: sddm.canReboot

            contentItem: Text {
                text: "⟳"
                font.pixelSize: 20
                color: root.secondaryColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: 20
                color: restartButton.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
            }

            onClicked: sddm.reboot()
            ToolTip.text: "Restart"
            ToolTip.visible: hovered
        }

        // Shutdown
        Button {
            id: shutdownButton
            width: 40
            height: 40
            visible: sddm.canPowerOff

            contentItem: Text {
                text: "⏻"
                font.pixelSize: 18
                color: root.secondaryColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: 20
                color: shutdownButton.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
            }

            onClicked: sddm.powerOff()
            ToolTip.text: "Shut Down"
            ToolTip.visible: hovered
        }
    }

    // Connection handler
    Connections {
        target: sddm
        function onLoginFailed() {
            errorMessage.text = "Login failed. Please try again."
            passwordInput.text = ""
            passwordInput.focus = true
        }
        function onLoginSucceeded() {
            errorMessage.text = ""
        }
    }

    // Focus password on load
    Component.onCompleted: {
        passwordInput.forceActiveFocus()
    }
}
