import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import ".."

PopupWindow {
    id: root

    property int menuWidth: 0
    property var closeCallback: function () {}
    anchor.window: taskbar
    anchor.rect.x: menuWidth
    anchor.rect.y: parentWindow.implicitHeight
    implicitWidth: 480
    implicitHeight: 276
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
            windowTitle: "Your Computer"
            windowTitleIcon: "\ue30c"
            windowTitleDecorationWidth: 150
            Item {
                id: content
                anchors.fill: startMenuFrame
                anchors.margins: 18
                anchors.topMargin: frame.topOffset + 18

                ColumnLayout {
                    spacing: 10
                    RowLayout {
                        spacing: 10
                        implicitWidth: content.width

                        Item {
                            implicitWidth: 150
                            implicitHeight: 150
                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                color: Qt.rgba(1, 1, 1, 0.05)
                                border.color: Qt.rgba(1, 1, 1, 0.10)
                                border.width: 1
                                clip: true

                                Image {
                                    asynchronous: true
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    source: Config.settings.systemProfileImageSource ? Qt.resolvedUrl(Config.settings.systemProfileImageSource) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    clip: true
                                }
                            }
                        }
                        Item {
                            id: headerContent
                            Layout.fillWidth: true
                            implicitHeight: 150
                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                color: Qt.rgba(1, 1, 1, 0.045)
                                border.color: Qt.rgba(1, 1, 1, 0.09)
                                border.width: 1
                            }

                            Item {
                                anchors.fill: parent
                                anchors.margins: 12
                                ColumnLayout {
                                    spacing: 10

                                    RowLayout {
                                        spacing: 8
                                        Text {
                                            font.family: iconFont.name
                                            font.pixelSize: 15
                                            text: "\ue161"
                                            color: Config.colors.accent
                                        }
                                        Text {
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                            text: Config.settings.systemDetails.osName || ""
                                            color: "#F5F5F7"
                                        }
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Text {
                                            font.family: iconFont.name
                                            font.pixelSize: 15
                                            text: "\ue394"
                                            color: Config.colors.accent
                                        }
                                        Text {
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                            text: Config.settings.systemDetails.osVersion || ""
                                            color: "#F5F5F7"
                                        }
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Text {
                                            font.family: iconFont.name
                                            font.pixelSize: 15
                                            text: "\uf7a3"
                                            color: Config.colors.accent
                                        }
                                        Text {
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                            text: Config.settings.systemDetails.ram || ""
                                            color: "#F5F5F7"
                                        }
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Text {
                                            font.family: iconFont.name
                                            font.pixelSize: 15
                                            text: "\ue322"
                                            color: Config.colors.accent
                                        }
                                        Text {
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                            text: Config.settings.systemDetails.cpu || ""
                                            color: "#F5F5F7"
                                        }
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Text {
                                            font.family: iconFont.name
                                            font.pixelSize: 15
                                            text: "\ue2ac"
                                            color: Config.colors.accent
                                        }

                                        Text {
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                            text: Config.settings.systemDetails.gpu || ""
                                            color: "#F5F5F7"
                                        }
                                    }
                                }
                            }
                        }
                    }
                    RowLayout {
                        spacing: 10
                        implicitWidth: content.width

                        Item {
                            implicitWidth: 150
                            implicitHeight: 60
                            Rectangle {
                                anchors.fill: parent
                                radius: 12
                                color: Qt.rgba(1, 1, 1, 0.04)
                                border.color: Qt.rgba(1, 1, 1, 0.08)
                                border.width: 1
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 60
                            RowLayout {
                                spacing: 14

                                Button {
                                    id: filesButton
                                    implicitHeight: 60
                                    implicitWidth: 60

                                    onClicked: {
                                        Quickshell.execDetached(Config.settings.execCommands.files);
                                        root.closeStartMenu();
                                        root.closeCallback();
                                    }

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 12
                                        color: filesButton.pressed
                                            ? Qt.rgba(1, 1, 1, 0.16)
                                            : (filesButton.hovered ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.05))
                                        border.color: Qt.rgba(1, 1, 1, 0.09)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 100 } }
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        font.family: iconFont.name
                                        font.pixelSize: 30
                                        color: "#F5F5F7"
                                        text: "\ue2c7"
                                    }
                                }
                                Button {
                                    id: terminalButton
                                    implicitHeight: 60
                                    implicitWidth: 60

                                    onClicked: {
                                        Quickshell.execDetached(Config.settings.execCommands.terminal);
                                        root.closeStartMenu();
                                        root.closeCallback();
                                    }

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 12
                                        color: terminalButton.pressed
                                            ? Qt.rgba(1, 1, 1, 0.16)
                                            : (terminalButton.hovered ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.05))
                                        border.color: Qt.rgba(1, 1, 1, 0.09)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 100 } }
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        font.family: iconFont.name
                                        font.pixelSize: 30
                                        color: "#F5F5F7"
                                        text: "\ueb8e"
                                    }
                                }
                                Button {
                                    id: settingsButton
                                    implicitHeight: 60
                                    implicitWidth: 60

                                    onClicked: {
                                        Config.openSettingsWindow = true;
                                        root.closeStartMenu();
                                        root.closeCallback();
                                    }

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 12
                                        color: settingsButton.pressed
                                            ? Qt.rgba(1, 1, 1, 0.16)
                                            : (settingsButton.hovered ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.05))
                                        border.color: Qt.rgba(1, 1, 1, 0.09)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 100 } }
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        font.family: iconFont.name
                                        font.pixelSize: 30
                                        color: "#F5F5F7"
                                        text: "\ue8b8"
                                    }
                                }
                                Button {
                                    id: powerButton
                                    implicitHeight: 60
                                    implicitWidth: 60

                                    onClicked: {
                                        Quickshell.execDetached("poweroff");
                                        root.closeStartMenu();
                                        root.closeCallback();
                                    }

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 12
                                        color: powerButton.pressed
                                            ? Qt.rgba(1.0, 0.271, 0.227, 0.35)
                                            : (powerButton.hovered ? Qt.rgba(1.0, 0.271, 0.227, 0.20) : Qt.rgba(1, 1, 1, 0.05))
                                        border.color: powerButton.hovered ? "#FF453A" : Qt.rgba(1, 1, 1, 0.09)
                                        border.width: 1

                                        Behavior on color { ColorAnimation { duration: 100 } }
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        font.family: iconFont.name
                                        font.pixelSize: 30
                                        color: powerButton.hovered ? "#FF453A" : "#F5F5F7"
                                        text: "\uf418"
                                    }
                                }
                            }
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

    function openStartMenu() {
        if (closeAnimation.running) {
            closeAnimation.stop();
        }
        root.visible = true;
        frame.opacity = 1;
        openAnimation.start();
    }

    function closeStartMenu() {
        if (openAnimation.running) {
            openAnimation.stop();
        }
        closeAnimation.start();
    }
}
