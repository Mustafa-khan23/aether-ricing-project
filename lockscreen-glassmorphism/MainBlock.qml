/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2026 Glassmorphism Theme Customization

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import Qt5Compat.GraphicalEffects

import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker

import org.kde.breeze.components

SessionManagementScreen {
    id: sessionManager

    readonly property alias mainPasswordBox: passwordBox
    property bool lockScreenUiVisible: false
    property alias showPassword: passwordBox.showPassword

    //the y position that should be ensured visible when the on screen keyboard is visible
    property int visibleBoundary: mapFromItem(loginButton, 0, 0).y
    onHeightChanged: visibleBoundary = mapFromItem(loginButton, 0, 0).y + loginButton.height + Kirigami.Units.smallSpacing

    signal passwordResult(string password)

    onUserSelected: {
        const nextControl = (passwordBox.visible ? passwordBox : loginButton);
        nextControl.forceActiveFocus(Qt.TabFocusReason);
    }

    function startLogin() {
        const password = passwordBox.text
        loginButton.forceActiveFocus();
        passwordResult(password);
    }

    // ═══════════════════════════════════════════════════════════
    // GLASSMORPHISM: Password input row with custom styling
    // ═══════════════════════════════════════════════════════════
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing * 2

        // Custom styled password field wrapper
        Rectangle {
            id: passwordFieldBg
            Layout.fillWidth: true
            Layout.preferredHeight: passwordBox.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: 14
            color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: passwordBox.activeFocus
                          ? Qt.rgba(100/255, 160/255, 255/255, 0.5)
                          : Qt.rgba(1, 1, 1, 0.12)

            Behavior on border.color {
                ColorAnimation {
                    duration: 250
                    easing.type: Easing.InOutQuad
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 250
                    easing.type: Easing.InOutQuad
                }
            }

            // Glow ring on focus
            Rectangle {
                anchors.fill: parent
                anchors.margins: -2
                radius: parent.radius + 2
                color: "transparent"
                border.width: 2
                border.color: Qt.rgba(100/255, 160/255, 255/255, 0.15)
                opacity: passwordBox.activeFocus ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            PlasmaExtras.PasswordField {
                id: passwordBox
                anchors.fill: parent
                anchors.margins: 2
                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                text: PasswordSync.password

                placeholderText: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:placeholder in text field", "Password")
                focus: true
                enabled: !authenticator.graceLocked

                // In Qt this is implicitly active based on focus rather than visibility
                cursorVisible: visible

                onAccepted: {
                    if (sessionManager.lockScreenUiVisible) {
                        sessionManager.startLogin();
                    }
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Left && !text) {
                        sessionManager.userList.decrementCurrentIndex();
                        event.accepted = true
                    }
                    if (event.key === Qt.Key_Right && !text) {
                        sessionManager.userList.incrementCurrentIndex();
                        event.accepted = true
                    }
                }

                Connections {
                    target: root
                    function onClearPassword() {
                        passwordBox.forceActiveFocus()
                        passwordBox.text = "";
                        passwordBox.text = Qt.binding(() => PasswordSync.password);
                    }
                    function onNotificationRepeated() {
                        sessionManager.playHighlightAnimation();
                    }
                }
            }
        }

        Binding {
            target: PasswordSync
            property: "password"
            value: passwordBox.text
        }

        // ═══════════════════════════════════════════════════════════
        // GLASSMORPHISM: Unlock button with blue accent
        // ═══════════════════════════════════════════════════════════
        Rectangle {
            id: unlockButtonBg
            Layout.preferredHeight: passwordFieldBg.Layout.preferredHeight
            Layout.preferredWidth: Layout.preferredHeight
            radius: 14
            color: loginButton.hovered
                   ? Qt.rgba(100/255, 160/255, 255/255, 0.35)
                   : Qt.rgba(100/255, 160/255, 255/255, 0.2)
            border.width: 1
            border.color: loginButton.hovered
                          ? Qt.rgba(100/255, 160/255, 255/255, 0.6)
                          : Qt.rgba(100/255, 160/255, 255/255, 0.3)

            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.InOutQuad
                }
            }
            Behavior on border.color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.InOutQuad
                }
            }

            // Press animation
            scale: loginButton.pressed ? 0.92 : 1.0
            Behavior on scale {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.InOutQuad
                }
            }

            PlasmaComponents3.Button {
                id: loginButton
                anchors.fill: parent
                Accessible.name: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button accessible only", "Unlock")

                icon.name: LayoutMirroring.enabled ? "go-previous" : "go-next"

                background: Item {} // Transparent - our glass wrapper handles visuals
                flat: true

                onClicked: sessionManager.startLogin()
                Keys.onEnterPressed: clicked()
                Keys.onReturnPressed: clicked()
            }
        }
    }

    // ═══════════════════════════════════════════════════════════
    // Fingerprint / Smartcard labels (preserved from original)
    // ═══════════════════════════════════════════════════════════
    component FailableLabel : PlasmaComponents3.Label {
        id: _failableLabel
        required property int kind
        required property string label

        visible: authenticator.authenticatorTypes & kind
        text: label
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        Layout.fillWidth: true

        RejectPasswordAnimation {
            id: _rejectAnimation
            target: _failableLabel
            onFinished: _timer.restart()
        }

        Connections {
            target: authenticator
            function onNoninteractiveError(kind, authenticator) {
                if (kind & _failableLabel.kind) {
                    _failableLabel.text = Qt.binding(() => authenticator.errorMessage)
                    _rejectAnimation.start()
                }
            }
        }
        Timer {
            id: _timer
            interval: Kirigami.Units.humanMoment
            onTriggered: {
                _failableLabel.text = Qt.binding(() => _failableLabel.label)
            }
        }
    }

    FailableLabel {
        kind: ScreenLocker.Authenticator.Fingerprint
        label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your fingerprint on the reader)")
    }
    FailableLabel {
        kind: ScreenLocker.Authenticator.Smartcard
        label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your smartcard)")
    }
}
