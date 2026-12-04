import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

import ".."

Scope {
    id: statsScope

    property alias visible: statsWindow.visible

    // =========================================================
    // CUSTOMIZATION PARAMETERS
    // =========================================================
    property real scaleFactor: 1.3
    property int xPosition: 2050
    property int yPosition: 650
    // =========================================================

    // Data Properties
    property int cpuTemp: 0
    property int ramUsedMb: 0
    property int ramTotalMb: 1
    property string diskUsedStr: "0G"
    property string diskTotalStr: "0G"

    // Calculated Percentages
    property real ramPercent: Math.min(1.0, Math.max(0, ramUsedMb / ramTotalMb))
    property real diskPercent: 0.0
    property real tempPercent: Math.min(1.0, Math.max(0, cpuTemp / 100.0))

    // Single Process command emitting a one-line formatted string: "TEMP|RAM_USED|RAM_TOTAL|DISK_USED|DISK_TOTAL|DISK_PERC"
    Process {
        id: statsProcess
        command: [
            "bash", "-c",
            "T=$(cat /sys/class/hwmon/hwmon*/temp*_input 2>/dev/null | sort -nr | head -n1 || cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0); " +
            "RAM=($(free -m | awk '/Mem:/ {print $3\" \"$2}')); " +
            "DISK=($(df -h -P /home 2>/dev/null | awk 'END{print $3\" \"$2\" \"$5}')); " +
            "echo \"$T|${RAM[0]}|${RAM[1]}|${DISK[0]}|${DISK[1]}|${DISK[2]}\""
        ]
        running: false

        stdout: SplitParser {
            onRead: data => {
                var cleanData = data.trim();
                if (!cleanData) return;

                var parts = cleanData.split("|");
                if (parts.length >= 6) {
                    // 1. CPU Temp
                    var rawTemp = parseInt(parts[0]) || 0;
                    statsScope.cpuTemp = rawTemp > 1000 ? Math.round(rawTemp / 1000) : rawTemp;

                    // 2. RAM Usage
                    statsScope.ramUsedMb = parseInt(parts[1]) || 0;
                    statsScope.ramTotalMb = parseInt(parts[2]) || 1;

                    // 3. Disk Space
                    statsScope.diskUsedStr = parts[3];
                    statsScope.diskTotalStr = parts[4];
                    var parsedDiskPerc = parseInt(parts[5].replace("%", "")) || 0;
                    statsScope.diskPercent = Math.min(1.0, Math.max(0, parsedDiskPerc / 100.0));
                }
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProcess.running) {
                statsProcess.running = true;
            }
        }
    }

    PanelWindow {
        id: statsWindow
        screen: Quickshell.screens[0]
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Bottom

        anchors {
            top: true
            left: true
        }

        margins {
            top: statsScope.yPosition
            left: statsScope.xPosition
        }

        implicitWidth: Math.round(360 * statsScope.scaleFactor)
        implicitHeight: Math.round(150 * statsScope.scaleFactor)

        GlassCard {
            id: statsCard
            anchors.fill: parent
            scaleFactor: statsScope.scaleFactor
            showHeader: true
            headerIcon: "\u25A0"
            headerText: "System"
            // accentColor left unset — inherits the theme accent from GlassCard

            // Three lightness tiers of the same theme accent, so the
            // CPU/RAM/Disk bars stay visually distinct without needing
            // separate hardcoded colors.
            readonly property color tierCpu: statsCard.accentColor
            readonly property color tierRam: Qt.lighter(statsCard.accentColor, 1.25)
            readonly property color tierDisk: Qt.lighter(statsCard.accentColor, 1.5)

            // Reusable stat row component defined inline via Repeater + model
            ColumnLayout {
                anchors.fill: parent
                spacing: Math.round(10 * statsScope.scaleFactor)

                // --- CPU Temp ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "CPU Temp"
                            color: "#98989D"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            Layout.fillWidth: true
                        }
                        Text {
                            text: statsScope.cpuTemp + "°C"
                            color: statsScope.cpuTemp > 75 ? "#FF453A" : "#F5F5F7"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            font.weight: Font.DemiBold
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(6 * statsScope.scaleFactor)
                        radius: height / 2
                        color: Qt.rgba(1, 1, 1, 0.08)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            radius: height / 2
                            width: Math.max(height, parent.width * statsScope.tempPercent)
                            color: statsScope.cpuTemp > 75 ? "#FF453A" : statsCard.tierCpu
                        }
                    }
                }

                // --- RAM ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Memory"
                            color: "#98989D"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            Layout.fillWidth: true
                        }
                        Text {
                            text: (statsScope.ramUsedMb / 1024).toFixed(1) + " / " + (statsScope.ramTotalMb / 1024).toFixed(1) + " GB"
                            color: "#F5F5F7"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            font.weight: Font.DemiBold
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(6 * statsScope.scaleFactor)
                        radius: height / 2
                        color: Qt.rgba(1, 1, 1, 0.08)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            radius: height / 2
                            width: Math.max(height, parent.width * statsScope.ramPercent)
                            color: statsCard.tierRam
                        }
                    }
                }

                // --- Disk ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Disk (/)"
                            color: "#98989D"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            Layout.fillWidth: true
                        }
                        Text {
                            text: statsScope.diskUsedStr + " / " + statsScope.diskTotalStr
                            color: "#F5F5F7"
                            font.family: "Inter"
                            font.pixelSize: Math.round(11 * statsScope.scaleFactor)
                            font.weight: Font.DemiBold
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(6 * statsScope.scaleFactor)
                        radius: height / 2
                        color: Qt.rgba(1, 1, 1, 0.08)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            radius: height / 2
                            width: Math.max(height, parent.width * statsScope.diskPercent)
                            color: statsCard.tierDisk
                        }
                    }
                }
            }
        }
    }
}
