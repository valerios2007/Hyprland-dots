//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

/* NOTE: CHANGE THESE IF YOU WANT TO USE A DIFFERENT ICON THEME:*/
//@ pragma IconTheme RetroismIcons
//@ pragma Env QS_ICON_THEME=RetroismIcons

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell

import qs.taskbar as Taskbar
import "./popups" as Popups
import qs.widgets as Widgets
import qs

Scope {
    id: root

    // --- Widget Visibility States ---
    property bool showClock: true
    property bool showStats: true
    property bool showVisualizer: true
    property bool showLyrics: true

    // --- Global Font Size Parameters ---
    property int fontSizeBase: 11
    property int fontSizeHeader: 14
    property int fontSizeSmall: 9

    FontLoader {
        id: iconFont
        source: "fonts/MaterialSymbolsSharp_Filled_36pt-Regular.ttf"
    }

    FontLoader {
        id: fontMonaco
        source: "fonts/Monaco.ttf"
    }
    FontLoader {
        id: fontCharcoal
        source: "fonts/Charcoal.ttf"
    }

    // --- Core Shell Components ---
    Taskbar.Bar {}
    Popups.Lockscreen {}

    Widgets.ClockWidget {
        visible: root.showClock
    }
    Widgets.SystemStatsWidget {
        visible: root.showStats
    }
    Widgets.VisualizerWidget {
        visible: root.showVisualizer
    }
    Widgets.LyricsWidget {
        visible: root.showLyrics
    }

    FloatingWindow {
        id: settingsWindow
        reloadableId: "RetroismSettingsWindow"
        visible: Config.openSettingsWindow

        color: "transparent"
        implicitWidth: 350
        implicitHeight: 290
        minimumSize: Qt.size(350, 290)
        maximumSize: Qt.size(350, 290)

        Item {
            width: 350
            height: 290

            Popups.PopupWindowFrame {
                id: settingsWindowFrame
                windowTitle: "Settings"
                windowTitleIcon: "\ue8b8"
                windowTitleDecorationWidth: (settingsWindow.width / 2) - 70

                anchors.leftMargin: -1
                anchors.bottomMargin: -1
                anchors.rightMargin: -1

                Item {
                    id: content
                    anchors.fill: settingsWindowFrame
                    anchors.margins: 10
                    anchors.topMargin: 20 + 10
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 6

                        // --- Section 1: Desktop Widgets ---
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 160
                            radius: 12
                            color: Config.colors.base
                            border.color: Config.colors.outline
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 5
                                    Text {
                                        text: "\ue871"
                                        font.family: iconFont.name
                                        font.pixelSize: root.fontSizeBase + 1
                                        color: Config.colors.text
                                    }
                                    Text {
                                        text: "Desktop Widgets"
                                        font.family: fontMonaco.name
                                        font.pixelSize: root.fontSizeBase
                                        font.bold: true
                                        color: Config.colors.text
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 1
                                    color: Config.colors.shadow
                                }

                                // --- Toggle 1: Clock ---
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Text {
                                        text: "Desktop Clock Window"
                                        font.family: fontMonaco.name
                                        font.pixelSize: root.fontSizeSmall
                                        color: Config.colors.text
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        implicitWidth: 38
                                        implicitHeight: 22
                                        radius: height / 2
                                        color: root.showClock ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.14)
                                        border.color: root.showClock ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.18)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Rectangle {
                                            width: 18
                                            height: 18
                                            radius: width / 2
                                            x: root.showClock ? parent.width - width - 2 : 2
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: "#FFFFFF"

                                            Behavior on x {
                                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.showClock = !root.showClock
                                        }
                                    }
                                }

                                // --- Toggle 2: Stats ---
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Text {
                                        text: "System Statistics Monitor"
                                        font.family: fontMonaco.name
                                        font.pixelSize: root.fontSizeSmall
                                        color: Config.colors.text
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        implicitWidth: 38
                                        implicitHeight: 22
                                        radius: height / 2
                                        color: root.showStats ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.14)
                                        border.color: root.showStats ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.18)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Rectangle {
                                            width: 18
                                            height: 18
                                            radius: width / 2
                                            x: root.showStats ? parent.width - width - 2 : 2
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: "#FFFFFF"

                                            Behavior on x {
                                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.showStats = !root.showStats
                                        }
                                    }
                                }

                                // --- Toggle 3: Visualizer ---
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Text {
                                        text: "Audio Spectrum Visualizer"
                                        font.family: fontMonaco.name
                                        font.pixelSize: root.fontSizeSmall
                                        color: Config.colors.text
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        implicitWidth: 38
                                        implicitHeight: 22
                                        radius: height / 2
                                        color: root.showVisualizer ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.14)
                                        border.color: root.showVisualizer ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.18)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Rectangle {
                                            width: 18
                                            height: 18
                                            radius: width / 2
                                            x: root.showVisualizer ? parent.width - width - 2 : 2
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: "#FFFFFF"

                                            Behavior on x {
                                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.showVisualizer = !root.showVisualizer
                                        }
                                    }
                                }

                                // --- Toggle 4: Spotify Lyrics ---
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Text {
                                        text: "Spotify Track Lyrics"
                                        font.family: fontMonaco.name
                                        font.pixelSize: root.fontSizeSmall
                                        color: Config.colors.text
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        implicitWidth: 38
                                        implicitHeight: 22
                                        radius: height / 2
                                        color: root.showLyrics ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.14)
                                        border.color: root.showLyrics ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.18)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Rectangle {
                                            width: 18
                                            height: 18
                                            radius: width / 2
                                            x: root.showLyrics ? parent.width - width - 2 : 2
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: "#FFFFFF"

                                            Behavior on x {
                                                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.showLyrics = !root.showLyrics
                                        }
                                    }
                                }
                            }
                        }

                        // --- Section 2: Linux Retroism Info Footer ---
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 75
                            radius: 12
                            color: Config.colors.highlight
                            border.width: 1
                            border.color: Config.colors.outline

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 2

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    font.family: fontMonaco.name
                                    font.pixelSize: root.fontSizeHeader
                                    font.bold: true
                                    text: "Linux Retroism " + Config.settings.version
                                    color: Config.colors.text
                                }

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    horizontalAlignment: Text.AlignHCenter
                                    font.family: fontMonaco.name
                                    font.pixelSize: root.fontSizeSmall - 1
                                    text: "Version 0.1 is very early and under active development.\nLook forward to future releases on github ~ diinki"
                                    color: Config.colors.text
                                }
                            }
                        }
                    }
                }
            }
        }

        onClosed: {
            Config.openSettingsWindow = false;
        }
    }
}
