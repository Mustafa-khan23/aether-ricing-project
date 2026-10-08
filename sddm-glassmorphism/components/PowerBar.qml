/**
 * Pixie Glassmorphism - PowerBar Component
 * Enhanced with glassmorphism styling and improved hitboxes
 * Original Author: xCaptaiN09
 */
import QtQuick 2.15

Row {
    id: powerBarRoot
    spacing: 8
    height: 44

    property color textColor: "white"
    property color accentColor: "#4A9EFF"
    property color glassColor: Qt.rgba(1, 1, 1, 0.08)

    FontLoader { id: iconFont; source: "../assets/fonts/MaterialDesignIcons.ttf" }

    // Battery indicator
    Rectangle {
        id: batteryPill
        visible: typeof battery !== "undefined" && typeof battery.percent !== "undefined"
        width: batteryRow.width + 20
        height: 36
        radius: 18
        color: batteryHover.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : glassColor
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.06)
        anchors.verticalCenter: parent.verticalCenter

        Behavior on color { ColorAnimation { duration: 200 } }

        Row {
            id: batteryRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                id: batteryText
                text: (typeof battery !== "undefined" ? battery.percent : "0") + "%"
                color: textColor
                font.pixelSize: 13
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                id: batteryIcon
                text: (typeof battery !== "undefined" && battery.charging) ? "󱐋" : "󰁹"
                color: accentColor
                font.pixelSize: 16
                font.family: iconFont.name
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: batteryHover
            anchors.fill: parent
            hoverEnabled: true
        }

        Timer {
            interval: 5000
            running: typeof battery !== "undefined" && battery.present
            repeat: true
            onTriggered: {
                batteryText.text = battery.percent + "%"
                batteryIcon.text = battery.charging ? "󱐋" : "󰁹"
            }
        }
    }

    // Keyboard Layout
    Rectangle {
        visible: typeof keyboard !== "undefined" && keyboard.layouts.length > 1
        width: kbdText.width + 20
        height: 36
        radius: 18
        color: kbdArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : glassColor
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.06)
        anchors.verticalCenter: parent.verticalCenter

        Behavior on color { ColorAnimation { duration: 200 } }

        Text {
            id: kbdText
            anchors.centerIn: parent
            text: (typeof keyboard !== "undefined" && keyboard.layouts[keyboard.currentLayout]) ? keyboard.layouts[keyboard.currentLayout].shortName : "US"
            color: textColor
            font.pixelSize: 13
            font.weight: Font.Medium
            font.capitalization: Font.AllUppercase
        }

        MouseArea {
            id: kbdArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
            }
        }
    }

    // Suspend
    Rectangle {
        width: 36; height: 36; radius: 18
        color: suspendArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : glassColor
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.06)
        anchors.verticalCenter: parent.verticalCenter
        Behavior on color { ColorAnimation { duration: 200 } }

        Text {
            anchors.centerIn: parent
            text: "󰤄"
            color: suspendArea.containsMouse ? accentColor : textColor
            font.pixelSize: 18
            font.family: iconFont.name
            Behavior on color { ColorAnimation { duration: 200 } }
        }
        MouseArea {
            id: suspendArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sddm.suspend()
        }
    }

    // Restart
    Rectangle {
        width: 36; height: 36; radius: 18
        color: rebootArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : glassColor
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.06)
        anchors.verticalCenter: parent.verticalCenter
        Behavior on color { ColorAnimation { duration: 200 } }

        Text {
            anchors.centerIn: parent
            text: "󰑐"
            color: rebootArea.containsMouse ? accentColor : textColor
            font.pixelSize: 18
            font.family: iconFont.name
            Behavior on color { ColorAnimation { duration: 200 } }
        }
        MouseArea {
            id: rebootArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sddm.reboot()
        }
    }

    // Shutdown
    Rectangle {
        width: 36; height: 36; radius: 18
        color: shutdownArea.containsMouse ? Qt.rgba(1, 1, 1, 0.15) : glassColor
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.06)
        anchors.verticalCenter: parent.verticalCenter
        Behavior on color { ColorAnimation { duration: 200 } }

        Text {
            anchors.centerIn: parent
            text: "󰐥"
            color: shutdownArea.containsMouse ? "#FF6B6B" : textColor
            font.pixelSize: 18
            font.family: iconFont.name
            Behavior on color { ColorAnimation { duration: 200 } }
        }
        MouseArea {
            id: shutdownArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sddm.powerOff()
        }
    }
}
