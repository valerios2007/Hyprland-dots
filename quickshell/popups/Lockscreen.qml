import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Effects
import QtCore

import ".."

Scope {
    id: lockscreenScope

    property bool isLocked: false

    function doLock() {
        lockscreenScope.isLocked = true;
        Quickshell.exec(["playerctl", "pause"]);
        Quickshell.exec(["hyprctl", "dispatch", "submap", "lock"]);
    }

    function doUnlock() {
        lockscreenScope.isLocked = false;
        Quickshell.exec(["hyprctl", "dispatch", "submap", "reset"]);
    }

    IpcHandler {
        target: "lockscreen"

        function toggle() {
            if (!lockscreenScope.isLocked) {
                lockscreenScope.doLock();
            }
        }

        function lock() {
            lockscreenScope.doLock();
        }

        function unlock() {
            lockscreenScope.doUnlock();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: lockscreenWindow
            required property var modelData

            screen: modelData
            visible: lockscreenScope.isLocked
            color: "transparent"

            WlrLayershell.namespace: "lockscreen"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: lockscreenScope.isLocked ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            // Dark semi-transparent tint that triggers Hyprland layer blur
            Rectangle {
                anchors.fill: parent
                color: "#59000000"

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    onClicked: (mouse) => mouse.accepted = true
                    onPressed: (mouse) => mouse.accepted = true
                    onReleased: (mouse) => mouse.accepted = true
                }
            }

            onVisibleChanged: {
                if (visible) {
                    passwordInput.text = "";
                    errorMessage.visible = false;
                    passwordInput.forceActiveFocus();
                }
            }

            // Authentication Process
            Process {
                id: pamCheck
                command: ["sh", "-c", "echo '" + passwordInput.text + "' | su -c true $(whoami) 2>/dev/null || echo '" + passwordInput.text + "' | sudo -S -v 2>/dev/null"]
                onExited: (exitCode) => {
                    if (exitCode === 0) {
                        lockscreenScope.doUnlock();
                        passwordInput.text = "";
                        errorMessage.visible = false;
                    } else {
                        errorMessage.visible = true;
                        passwordInput.text = "";
                        passwordInput.forceActiveFocus();
                    }
                }
            }

            // Hardware Info Readers
            Process {
                id: cpuTempReader
                command: ["sh", "-c", "for zone in /sys/class/thermal/thermal_zone*/temp; do t=$(cat $zone 2>/dev/null); if [ $t -gt 25000 ]; then echo \"$((t/1000))°C\"; exit 0; fi; done; sensors 2>/dev/null | awk '/Package id 0|CPU:|Tctl/ {print $2}' | tr -d '+' | head -n1 || echo 'N/A'"]
                running: lockscreenScope.isLocked
                stdout: SplitParser {
                    onRead: data => {
                        if (data.trim().length > 0) {
                            rootStats.cpuTemp = data.trim();
                        }
                    }
                }
            }

            Process {
                id: ramReader
                command: ["sh", "-c", "free -h | awk '/Mem:/ {print $3 \" / \" $2}'"]
                running: lockscreenScope.isLocked
                stdout: SplitParser {
                    onRead: data => rootStats.ramUsage = data.trim()
                }
            }

            Process {
                id: diskReader
                command: ["sh", "-c", "df -h /home | awk 'NR==2 {print $3 \" / \" $2}'"]
                running: lockscreenScope.isLocked
                stdout: SplitParser {
                    onRead: data => rootStats.diskSpace = data.trim()
                }
            }

            Timer {
                interval: 3000
                running: lockscreenScope.isLocked
                repeat: true
                onTriggered: {
                    cpuTempReader.running = true;
                    ramReader.running = true;
                    diskReader.running = true;
                }
            }

            Timer {
                id: clockTimer
                interval: 1000
                running: lockscreenScope.isLocked
                repeat: true
                onTriggered: {
                    timeText.text = Qt.formatDateTime(new Date(), "h:mm");
                    dateText.text = Qt.formatDateTime(new Date(), "dddd, MMMM d");
                }
            }

            QtObject {
                id: rootStats
                property string cpuTemp: "..."
                property string ramUsage: "..."
                property string diskSpace: "..."
            }

            // --- Big centered clock, macOS lock-screen style ---
            ColumnLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.14
                spacing: 2

                Text {
                    id: timeText
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(new Date(), "h:mm")
                    font.family: "Inter"
                    font.pixelSize: 88
                    font.weight: Font.DemiBold
                    color: "#FFFFFF"
                }

                Text {
                    id: dateText
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(new Date(), "dddd, MMMM d")
                    font.family: "Inter"
                    font.pixelSize: 17
                    color: Qt.rgba(1, 1, 1, 0.72)
                }
            }

            // Lock Dialog Box
            Rectangle {
                id: lockDialog
                width: 380
                height: 320
                anchors.centerIn: parent
                anchors.verticalCenterOffset: parent.height * 0.10
                radius: 22
                color: Qt.rgba(0.11, 0.11, 0.13, 0.62)
                border.color: Qt.rgba(1, 1, 1, 0.10)
                border.width: 1

                // faux drop shadow
                Repeater {
                    model: 4
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -(index * 3)
                        radius: lockDialog.radius + (index * 3)
                        color: "#000000"
                        opacity: 0.05 - (index * 0.009)
                        y: 3 + index
                        z: -1
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 28
                    spacing: 14

                    // --- Avatar ---
                    // Note: Rectangle's `clip: true` only clips children to
                    // its rectangular bounding box — it ignores `radius`
                    // entirely, which is why this used to render square.
                    // MultiEffect's alpha mask gives a true circular crop.
                    // Uses the same Loader-wrapped MultiEffect pattern as
                    // the taskbar's SysTray icons.
                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 84
                        implicitHeight: 84

                        // Always-visible fallback so something shows even
                        // before the image loads or if masking ever fails.
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: Qt.rgba(1, 1, 1, 0.08)
                            border.color: Qt.rgba(1, 1, 1, 0.15)
                            border.width: 1
                        }

                        Image {
                            id: avatarImg
                            anchors.fill: parent
                            anchors.margins: 1
                            source: Config.settings.systemProfileImageSource ? Qt.resolvedUrl(Config.settings.systemProfileImageSource) : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: false
                            layer.enabled: true
                        }

                        Rectangle {
                            id: avatarCircleMask
                            anchors.fill: avatarImg
                            radius: width / 2
                            color: "#FFFFFF"
                            visible: false
                            layer.enabled: true
                        }

                        Loader {
                            anchors.fill: avatarImg
                            active: avatarImg.status === Image.Ready
                            sourceComponent: MultiEffect {
                                source: avatarImg
                                maskEnabled: true
                                maskSource: avatarCircleMask
                            }
                        }
                    }

                    // --- Password field ---
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 40
                            radius: 20
                            color: Qt.rgba(1, 1, 1, 0.08)
                            border.color: errorMessage.visible ? "#FF453A" : Qt.rgba(1, 1, 1, 0.12)
                            border.width: 1

                            Behavior on border.color { ColorAnimation { duration: 120 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 6
                                spacing: 6

                                TextField {
                                    id: passwordInput
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    echoMode: TextInput.Password
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    color: "#FFFFFF"
                                    placeholderText: "Password"
                                    placeholderTextColor: Qt.rgba(1, 1, 1, 0.4)
                                    focus: lockscreenScope.isLocked
                                    verticalAlignment: Text.AlignVCenter

                                    onAccepted: pamCheck.running = true

                                    background: Rectangle {
                                        color: "transparent"
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: 14
                                    color: Config.colors.accent

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u2192"
                                        color: "#FFFFFF"
                                        font.pixelSize: 15
                                        font.bold: true
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: pamCheck.running = true
                                    }
                                }
                            }
                        }

                        Text {
                            id: errorMessage
                            Layout.alignment: Qt.AlignHCenter
                            text: "Incorrect password"
                            font.family: "Inter"
                            font.pixelSize: 12
                            color: "#FF453A"
                            visible: false
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // --- Stats footer pill ---
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 14

                        Text {
                            text: rootStats.cpuTemp
                            font.family: "Inter"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.55)
                        }
                        Text {
                            text: "\u2022"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.3)
                        }
                        Text {
                            text: rootStats.ramUsage
                            font.family: "Inter"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.55)
                        }
                        Text {
                            text: "\u2022"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.3)
                        }
                        Text {
                            text: rootStats.diskSpace
                            font.family: "Inter"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.55)
                        }
                    }
                }
            }
        }
    }
}
