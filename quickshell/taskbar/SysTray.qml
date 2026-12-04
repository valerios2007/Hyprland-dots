import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import QtQuick.Effects
import Quickshell.Io

import qs
import "../widgets" as Widgets
import "../popups" as Popups

RowLayout {
    id: sysTrayRow
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.rightMargin: 12
    spacing: 4

    // Single shared menu instance — repositioned/retargeted per click
    // rather than one per tray icon.
    Popups.TrayMenu {
        id: trayMenu
        anchor.window: taskbar
    }

    Repeater {
        id: sysTray
        model: SystemTray.items.values

        MouseArea {
            id: trayItem
            property SystemTrayItem item: modelData
            implicitWidth: 22
            implicitHeight: 22
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            hoverEnabled: true

            onClicked: mouse => {
                if (item.hasMenu) {
                    var pos = trayItem.mapToItem(taskbar.contentItem, 0, trayItem.height);
                    trayMenu.popup(item.menu, pos.x, pos.y);
                }
                mouse.accepted = true;
            }

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: trayItem.containsMouse || (trayMenu.visible && trayMenu.menuHandle === trayItem.item.menu)
                    ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }
            }

            IconImage {
                id: trayIcon
                source: trayItem.item.icon
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                visible: false
            }

            Loader {
                anchors.fill: trayIcon
                sourceComponent: MultiEffect {
                    source: trayIcon
                    saturation: Config.settings.bar.monochromeTrayIcons ? -1.0 : 0.0
                    contrast: Config.settings.bar.monochromeTrayIcons ? 0.7 : 0.0
                    opacity: trayItem.containsMouse ? 1.0 : 0.9
                    blurEnabled: false
                    shadowEnabled: false
                }
            }
        }
    }

    // --- Taskbar Clock & Date ---
    Item {
        id: taskbarClock
        implicitWidth: clockText.implicitWidth + 20
        implicitHeight: parent ? parent.height - 10 : 24

        property string dateTimeString: ""

        Process {
            id: clockProc
            command: ["date", "+%H:%M | %Y-%m-%d"]
            running: true
            stdout: SplitParser {
                onRead: data => {
                    var clean = data.trim();
                    if (clean) taskbarClock.dateTimeString = clean;
                }
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clockProc.running = true
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.06)
            border.color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
        }

        Text {
            id: clockText
            anchors.centerIn: parent
            text: taskbarClock.dateTimeString
            font.family: "Inter"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            // Fixed light color rather than Config.colors.text: this pill
            // always sits on a dark glass chip regardless of theme, and a
            // theme's text color may be tuned for a light base instead.
            color: "#F5F5F7"
        }
    }
}
