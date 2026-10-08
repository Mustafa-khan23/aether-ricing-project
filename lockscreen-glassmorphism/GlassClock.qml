/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2025 Thomas Duckworth <tduck@filotimoproject.org>
    SPDX-FileCopyrightText: 2026 Glassmorphism Theme Customization

    SPDX-License-Identifier: LGPL-2.0-or-later

    Glassmorphism Clock - A premium, modern digital clock with elegant
    typography, large time display, and beautifully styled date.
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    spacing: Kirigami.Units.smallSpacing * 2

    // ═══════════════════════════════════════════════════════════
    // GLASSMORPHISM: Large, clean time display
    // ═══════════════════════════════════════════════════════════
    PlasmaComponents3.Label {
        id: timeLabel
        text: Qt.formatTime(timeSource.dateTime, Qt.locale(), Locale.ShortFormat)
        textFormat: Text.PlainText
        style: root.softwareRendering ? Text.Outline : Text.Normal
        styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"

        // Premium typography
        font.pointSize: Math.round(Kirigami.Theme.defaultFont.pointSize * 8)
        font.weight: Font.Light
        font.letterSpacing: -4.0
        font.wordSpacing: 4.0
        renderType: Text.NativeRendering

        color: Qt.rgba(1, 1, 1, 0.95)

        Layout.alignment: Qt.AlignHCenter

        // Subtle fade-in animation
        opacity: 0
        Component.onCompleted: {
            opacity = 1;
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 1200
                easing.type: Easing.OutCubic
            }
        }
    }

    // ═══════════════════════════════════════════════════════════
    // GLASSMORPHISM: Elegant thin separator
    // ═══════════════════════════════════════════════════════════
    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: dateLabel.implicitWidth * 0.6
        Layout.preferredHeight: 1
        color: Qt.rgba(1, 1, 1, 0.15)
        radius: 1

        // Animated width on load
        Layout.maximumWidth: dateLabel.implicitWidth * 0.6
    }

    // ═══════════════════════════════════════════════════════════
    // GLASSMORPHISM: Beautifully styled date
    // ═══════════════════════════════════════════════════════════
    PlasmaComponents3.Label {
        id: dateLabel
        text: Qt.formatDate(timeSource.dateTime, Qt.locale(), Locale.LongFormat)
        textFormat: Text.PlainText
        style: root.softwareRendering ? Text.Outline : Text.Normal
        styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"

        font.pointSize: Math.round(Kirigami.Theme.defaultFont.pointSize * 2.2)
        font.weight: Font.Normal
        font.letterSpacing: 1.5
        font.capitalization: Font.AllUppercase
        renderType: Text.NativeRendering

        color: Qt.rgba(1, 1, 1, 0.65)

        Layout.alignment: Qt.AlignHCenter

        // Subtle fade-in with slight delay
        opacity: 0
        Component.onCompleted: {
            dateDelayTimer.start();
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 1000
                easing.type: Easing.OutCubic
            }
        }

        Timer {
            id: dateDelayTimer
            interval: 200
            onTriggered: dateLabel.opacity = 1
        }
    }

    // ═══════════════════════════════════════════════════════════
    // Clock data source
    // ═══════════════════════════════════════════════════════════
    PlasmaClock.Clock {
        id: timeSource
        trackSeconds: Qt.locale().timeFormat(Locale.ShortFormat).includes("s")
    }
}
