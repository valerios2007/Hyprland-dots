import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Qt.labs.folderlistmodel
import QtCore

import ".."

PopupWindow {
    id: root

    property int menuWidth: 0
    property url wallpaperDir: Qt.resolvedUrl(StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/.config/hypr/wallpapers")
    property var closeCallback: function () {}

    anchor.window: taskbar
    anchor.rect.x: menuWidth
    anchor.rect.y: parentWindow.implicitHeight
    implicitWidth: 460
    implicitHeight: 220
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
            id: wallpaperMenuFrame
            windowTitle: "Wallpapers"
            windowTitleIcon: "\ue3b6"
            windowTitleDecorationWidth: 160

            Item {
                id: content
                anchors.fill: wallpaperMenuFrame
                anchors.margins: 10
                anchors.topMargin: frame.topOffset + 14
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: Qt.rgba(1, 1, 1, 0.035)
                        border.color: Qt.rgba(1, 1, 1, 0.08)
                        border.width: 1
                        clip: true

                        ListView {
                            id: wallpaperList
                            anchors.fill: parent
                            anchors.margins: 8
                            orientation: ListView.Horizontal
                            spacing: 10
                            clip: true

                            model: FolderListModel {
                                id: folderModel
                                folder: root.wallpaperDir
                                nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
                                showDirs: false
                                showFiles: true
                            }

                            delegate: Item {
                                width: 130
                                height: 110

                                Button {
                                    id: wallpaperButton
                                    anchors.fill: parent

                                    onClicked: {
                                        let rawPath = decodeURIComponent(fileUrl.toString()).replace(/^file:\/\//, "");
                                        let monitorName = (taskbar && taskbar.screen && taskbar.screen.name) ? taskbar.screen.name : "";

                                        // Try hyprpaper reload command first, then fallback to explicit target
                                        Quickshell.execDetached(["hyprctl", "hyprpaper", "reload", monitorName + "," + rawPath]);
                                        Quickshell.execDetached(["hyprctl", "hyprpaper", "preload", rawPath]);
                                        Quickshell.execDetached(["hyprctl", "hyprpaper", "wallpaper", monitorName + "," + rawPath]);
                                        Quickshell.execDetached(["hyprctl", "hyprpaper", "wallpaper", "," + rawPath]);

                                        root.closeWallpaperMenu();
                                        root.closeCallback();
                                    }

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 12
                                        color: wallpaperButton.hovered ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.045)
                                        border.color: wallpaperButton.hovered ? Config.colors.accent : Qt.rgba(1, 1, 1, 0.09)
                                        border.width: 1
                                        clip: true

                                        Behavior on border.color { ColorAnimation { duration: 100 } }
                                        Behavior on color { ColorAnimation { duration: 100 } }

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 6
                                            spacing: 4

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                radius: 8
                                                color: Qt.rgba(0, 0, 0, 0.25)
                                                clip: true

                                                Image {
                                                    anchors.fill: parent
                                                    source: fileUrl
                                                    fillMode: Image.PreserveAspectCrop
                                                    asynchronous: true
                                                    smooth: true
                                                }
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideRight
                                                text: fileName
                                                font.family: fontMonaco.name
                                                font.pixelSize: 11
                                                color: "#F5F5F7"
                                            }
                                        }
                                    }

                                    HoverHandler {
                                        cursorShape: Qt.PointingHandCursor
                                    }
                                }
                            }
                        }

                        // Wheel Handler Overlay for Horizontal Scroll
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton
                            onWheel: (wheel) => {
                                var delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                                if (delta < 0) {
                                    wallpaperList.flick(-1200, 0);
                                } else {
                                    wallpaperList.flick(1200, 0);
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "Location:"
                            font.family: fontMonaco.name
                            font.pixelSize: 11
                            font.bold: true
                            color: "#F5F5F7"
                        }

                        Text {
                            Layout.fillWidth: true
                            text: decodeURIComponent(root.wallpaperDir.toString()).replace(/^file:\/\//, "")
                            font.family: fontMonaco.name
                            font.pixelSize: 11
                            elide: Text.ElideMiddle
                            color: Qt.rgba(1, 1, 1, 0.55)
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

    function openWallpaperMenu() {
        if (closeAnimation.running) {
            closeAnimation.stop();
        }
        root.visible = true;
        frame.opacity = 1;
        openAnimation.start();
    }

    function closeWallpaperMenu() {
        if (openAnimation.running) {
            openAnimation.stop();
        }
        closeAnimation.start();
    }
}
