import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell.Wayland

import ".."
import "../utils" as Utils

PopupWindow {
    id: root

    property int menuWidth: 0
    property int popupWidth: 600
    property int screenHeight: 0
    property var currentApps: []
    property var closeCallback: function () {}

    anchor.window: taskbar
    anchor.rect.x: Screen.width / 2 - menuWidth / 2
    anchor.rect.y: parentWindow.implicitHeight
    implicitWidth: taskbar.width
    implicitHeight: screenHeight - parentWindow.implicitHeight - 4
    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.closeCallback();
        }
    }
    Rectangle {
        id: frame
        opacity: 0
        anchors.horizontalCenter: parent.horizontalCenter
        implicitHeight: 350
        implicitWidth: root.popupWidth
        color: Qt.rgba(Config.colors.base.r, Config.colors.base.g, Config.colors.base.b, 0.92)
        radius: 18
        layer.enabled: true

        property int topOffset: 20

        PopupWindowFrame {
            id: startMenuFrame
            windowTitle: "Search"
            windowTitleIcon: "\ue8b6"
            windowTitleDecorationWidth: 190
            Item {
                id: content
                anchors.fill: startMenuFrame
                anchors.margins: 10
                anchors.topMargin: frame.topOffset + 20
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Rectangle {
                        Layout.alignment: Qt.AlignTop
                        Layout.fillWidth: true
                        implicitHeight: 44
                        radius: 12
                        color: Qt.rgba(1, 1, 1, 0.06)
                        border.color: Qt.rgba(1, 1, 1, 0.10)
                        border.width: 1
                        clip: true

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 4

                            Text {
                                Layout.leftMargin: 6
                                font.family: iconFont.name
                                font.pixelSize: 20
                                text: "\ue8b6"
                                color: Qt.rgba(1, 1, 1, 0.45)
                            }

                            TextField {
                                id: searchInput
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: ""
                                font.pixelSize: 16
                                font.family: fontMonaco.name
                                color: "#F5F5F7"
                                selectionColor: Config.colors.accent
                                padding: 2
                                selectByMouse: true
                                cursorVisible: false
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter
                                focus: true

                                background: Rectangle {
                                    color: "transparent"
                                }

                                Keys.onEscapePressed: {
                                    root.closeCallback();
                                }

                                Component.onCompleted: {
                                    searchInput.forceActiveFocus();
                                }
                                onAccepted: {
                                    if (root.currentApps.length === 1) {
                                        root.currentApps[0].execute();
                                        root.closeAppLauncher();
                                        root.closeCallback();
                                    }
                                }
                                onTextChanged: {
                                    root.currentApps = Utils.AppSearch.fuzzyQuery(searchInput.text);
                                }
                            }
                        }
                    }
                    Rectangle {
                        implicitWidth: parent.width
                        implicitHeight: parent.height - 60
                        radius: 12
                        color: Qt.rgba(1, 1, 1, 0.03)
                        border.color: Qt.rgba(1, 1, 1, 0.07)
                        border.width: 1
                        clip: true

                        ListView {
                            id: appsView
                            model: root.currentApps

                            anchors.fill: parent
                            anchors.margins: 6

                            flickableDirection: Flickable.VerticalFlick
                            boundsBehavior: Flickable.DragOverBounds
                            maximumFlickVelocity: 3500
                            clip: true

                            spacing: 4

                            delegate: Item {
                                width: parent.width
                                height: 42
                                Button {
                                    id: appRow
                                    width: parent.width
                                    height: 42

                                    background: Rectangle {
                                        anchors.fill: parent
                                        radius: 9
                                        color: appRow.pressed
                                            ? Qt.rgba(1, 1, 1, 0.14)
                                            : (mouse.hovered ? Qt.rgba(1, 1, 1, 0.09) : "transparent")

                                        Behavior on color { ColorAnimation { duration: 90 } }
                                    }
                                    onClicked: {
                                        modelData.execute();
                                        root.closeAppLauncher();
                                        root.closeCallback();
                                    }
                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: 0
                                        property var iconPath: Utils.AppSearch.getIcon(modelData.icon)
                                        Image {
                                            Layout.leftMargin: 10
                                            asynchronous: true
                                            Layout.maximumWidth: 24
                                            Layout.maximumHeight: 24
                                            antialiasing: true
                                            source: parent.iconPath
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            Layout.leftMargin: 10
                                            Layout.alignment: Qt.AlignLeft
                                            text: modelData.name
                                            color: "#F5F5F7"
                                            font.family: fontMonaco.name
                                            font.pixelSize: 13
                                        }
                                    }
                                    HoverHandler {
                                        id: mouse
                                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                        cursorShape: Qt.PointingHandCursor
                                    }
                                }
                            }

                            ScrollIndicator.horizontal: ScrollIndicator {
                                active: appsView.moving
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

    function openAppLauncher() {
        root.visible = true;
        root.currentApps = Utils.AppSearch.fuzzyQuery("A");
        searchInput.text = "";
        openAnimation.start();
    }

    function closeAppLauncher() {
        closeAnimation.start();
    }
}
