/**
 * Pixie Glassmorphism - Clock Component
 * Elegant large digital clock with date display
 * Original Author: xCaptaiN09 (Enhanced)
 */
import QtQuick 2.15

Item {
    id: clock
    width: 500
    height: 320

    property string fontFamily: "FlexRounded"
    property color accentColor: "#4A9EFF"
    property color textColor: "#E8ECF1"
    property bool use24Hour: false

    property string hoursStr: ""
    property string minutesStr: ""
    property string ampmStr: ""
    property string dateStr: ""

    function updateTime() {
        var date = new Date();
        var hours = date.getHours();
        var minutes = date.getMinutes();

        if (!use24Hour) {
            clock.ampmStr = hours >= 12 ? "PM" : "AM";
            hours = hours % 12;
            if (hours === 0) hours = 12;
        } else {
            clock.ampmStr = "";
        }

        clock.hoursStr = hours < 10 ? "0" + hours : "" + hours;
        clock.minutesStr = minutes < 10 ? "0" + minutes : "" + minutes;
        clock.dateStr = Qt.formatDateTime(new Date(), "dddd, MMMM d");
    }

    Component.onCompleted: updateTime()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: updateTime()
    }

    Column {
        anchors.centerIn: parent
        spacing: 8

        // Time display
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            // Hours
            Text {
                text: clock.hoursStr
                color: clock.textColor
                font.pixelSize: 120
                font.family: clock.fontFamily
                font.weight: Font.Medium
                font.letterSpacing: -2
                antialiasing: true
            }

            // Separator colon with subtle pulse
            Item {
                width: 30
                height: 120
                anchors.verticalCenter: parent.verticalCenter

                Column {
                    anchors.centerIn: parent
                    spacing: 20

                    Rectangle {
                        width: 8; height: 8; radius: 4
                        color: clock.accentColor
                        opacity: colonPulse.on ? 1.0 : 0.3
                        Behavior on opacity { NumberAnimation { duration: 400 } }
                    }
                    Rectangle {
                        width: 8; height: 8; radius: 4
                        color: clock.accentColor
                        opacity: colonPulse.on ? 1.0 : 0.3
                        Behavior on opacity { NumberAnimation { duration: 400 } }
                    }
                }

                Timer {
                    id: colonPulse
                    interval: 1000
                    running: true
                    repeat: true
                    property bool on: true
                    onTriggered: { on = !on }
                }
            }

            // Minutes
            Text {
                text: clock.minutesStr
                color: Qt.rgba(clock.textColor.r, clock.textColor.g, clock.textColor.b, 0.7)
                font.pixelSize: 120
                font.family: clock.fontFamily
                font.weight: Font.Medium
                font.letterSpacing: -2
                antialiasing: true
            }

            // AM/PM indicator
            Text {
                visible: clock.ampmStr !== ""
                text: clock.ampmStr
                color: clock.accentColor
                font.pixelSize: 22
                font.family: clock.fontFamily
                font.weight: Font.Medium
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 20
                leftPadding: 8
                opacity: 0.8
            }
        }

        // Date display
        Text {
            text: clock.dateStr
            color: Qt.rgba(clock.textColor.r, clock.textColor.g, clock.textColor.b, 0.5)
            font.pixelSize: 18
            font.family: clock.fontFamily
            font.weight: Font.Normal
            font.letterSpacing: 1
            anchors.horizontalCenter: parent.horizontalCenter
            antialiasing: true
        }
    }
}
