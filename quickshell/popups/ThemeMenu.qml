import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import qs

PopupWindow {
    id: root

    property int menuWidth: 0
    anchor.window: taskbar
    anchor.rect.x: menuWidth
    anchor.rect.y: parentWindow.implicitHeight
    implicitWidth: 620
    implicitHeight: 200
    color: "transparent"

    Rectangle {
        id: frame
        opacity: 0
        anchors.fill: parent
        color: Qt.rgba(Config.colors.base.r, Config.colors.base.g, Config.colors.base.b, 0.90)
        radius: 16
        layer.enabled: true

        property int topOffset: 20

        PopupWindowFrame {
            id: startMenuFrame
            windowTitle: "Themes"
            windowTitleIcon: "\ue40a"
            windowTitleDecorationWidth: 235
            Item {
                id: content
                anchors.fill: startMenuFrame
                anchors.margins: 12
                anchors.topMargin: frame.topOffset + 20
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: 122

                        Flickable {
                            id: flickable
                            anchors.fill: parent

                            contentWidth: row.width
                            contentHeight: row.height

                            flickableDirection: Flickable.HorizontalFlick
                            boundsBehavior: Flickable.DragOverBounds
                            maximumFlickVelocity: 3500

                            RowLayout {
                                id: row
                                spacing: 10
                                height: parent.height

                                Repeater {
                                    model: Object.keys(Config.themes)

                                    Button {
                                        id: themeCard
                                        implicitWidth: 150
                                        implicitHeight: 112
                                        opacity: pressed ? 0.7 : 1.0
                                        clip: true

                                        readonly property bool isActive: Config.settings.currentTheme === modelData
                                        readonly property color themeAccent: Config.themes[modelData].accent

                                        Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                                        scale: mouse.hovered ? 1.03 : 1.0

                                        onReleased: {
                                            Config.settings.currentTheme = modelData;
                                        }

                                        background: Rectangle {
                                            anchors.fill: parent
                                            radius: 14
                                            color: Qt.rgba(1, 1, 1, mouse.hovered ? 0.09 : 0.05)
                                            border.width: themeCard.isActive ? 2 : 1
                                            border.color: themeCard.isActive
                                                ? themeCard.themeAccent
                                                : Qt.rgba(1, 1, 1, 0.10)

                                            Behavior on border.color { ColorAnimation { duration: 120 } }
                                        }

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8

                                            // Rounded swatch preview instead of flat abutting strips
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 46
                                                radius: 10
                                                color: Config.themes[modelData].base
                                                border.color: Qt.rgba(0, 0, 0, 0.15)
                                                border.width: 1
                                                clip: true

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 5
                                                    spacing: 4

                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 4
                                                        color: Config.themes[modelData].accent
                                                    }
                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 4
                                                        color: Config.themes[modelData].highlight
                                                    }
                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 4
                                                        color: Config.themes[modelData].shadow
                                                    }
                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 4
                                                        color: Config.themes[modelData].text
                                                    }
                                                }
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                spacing: 4

                                                Text {
                                                    Layout.fillWidth: true
                                                    font.family: fontMonaco.name
                                                    font.pixelSize: 13
                                                    font.bold: themeCard.isActive
                                                    text: modelData
                                                    color: "#F5F5F7"
                                                }

                                                Text {
                                                    visible: themeCard.isActive
                                                    text: "\u2713"
                                                    font.pixelSize: 13
                                                    font.bold: true
                                                    color: themeCard.themeAccent
                                                }
                                            }
                                        }

                                        HoverHandler {
                                            id: mouse
                                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                            cursorShape: Qt.PointingHandCursor
                                        }
                                    }
                                }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton

                            onWheel: function (wheel) {
                                var delta = wheel.angleDelta.y * 0.2;
                                flickable.contentX = Math.max(0, Math.min(flickable.contentWidth - flickable.width, flickable.contentX - delta));
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6

                        Text {
                            font.family: fontCharcoal.name
                            font.pixelSize: 13
                            text: "Current Theme:"
                            color: Qt.rgba(1, 1, 1, 0.55)
                        }
                        Text {
                            font.family: fontMonaco.name
                            font.pixelSize: 13
                            font.bold: true
                            text: Config.settings.currentTheme
                            color: Config.colors.accent
                        }
                    }
                }
            }
        }

        OpacityAnimator {
            id: openAnimation
            target: frame
            from: 0
            to: 1
            duration: 140
            easing.type: Easing.OutCubic
        }
        OpacityAnimator {
            id: closeAnimation
            target: frame
            from: 1
            to: 0
            duration: 80
            easing.type: Easing.InOutQuad
            onFinished: root.visible = false
        }
    }

    function openThemeMenu() {
        root.visible = true;
        openAnimation.start();
    }

    function closeThemeMenu() {
        closeAnimation.start();
        Config.currentPopup = Config.SystemPopup.None;
    }
}
