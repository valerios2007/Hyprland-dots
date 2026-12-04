import Quickshell
import QtQuick
import QtQuick.Controls.Basic

import qs

Button {
    id: root

    property bool isToggled: false
    property string iconFontValue: "\ue5c3"
    property string toggledIconFontValue: "\ue5c5"

    implicitWidth: 22
    implicitHeight: 22

    background: Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        radius: 7
        color: root.isToggled
            ? Config.colors.accent
            : (mouse.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent")

        Behavior on color { ColorAnimation { duration: 100 } }

        Text {
            font.family: iconFont.name
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: root.isToggled ? 22 : 18
            text: root.isToggled ? root.toggledIconFontValue : root.iconFontValue
            // Untoggled icon tracks the selected theme's accent color.
            // When toggled, the background itself becomes solid accent,
            // so the icon switches to white to stay readable against it.
            color: root.isToggled ? "#FFFFFF" : Config.colors.accent

            Behavior on color { ColorAnimation { duration: 100 } }
        }
    }

    HoverHandler {
        id: mouse
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        cursorShape: Qt.PointingHandCursor
    }
}
