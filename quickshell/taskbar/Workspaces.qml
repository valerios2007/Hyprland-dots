import Quickshell
import Quickshell.Hyprland
import Quickshell.I3
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

import qs

RowLayout {
    id: workspaces
    spacing: 6
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter

    readonly property bool usingHyprland: Hyprland.workspaces.values.length > 0

    readonly property var currentWorkspaces: usingHyprland
        ? Hyprland.workspaces.values.filter(w => w.monitor && w.monitor.name === taskbar.screen.name && w.id > 0)
        : I3.workspaces.values.filter(w => w.monitor && w.monitor.name === taskbar.screen.name && w.number > 0)

    Repeater {
        model: workspaces.currentWorkspaces

        Button {
            id: control

            contentItem: Text {
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: workspaces.usingHyprland ? modelData.id : modelData.number
                font.family: fontMonaco.name
                width: 26
                height: 26
                font.pixelSize: Config.settings.bar.fontSize
                color: control.getTextColor()
            }

            onPressed: event => {
                if (workspaces.usingHyprland) {
                    Hyprland.dispatch(`workspace ${modelData.id}`);
                } else {
                    I3.dispatch(`workspace ${modelData.number}`);
                }
                event.accepted = true;
            }

            readonly property int focusedWindowId: workspaces.usingHyprland
                ? (Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1)
                : (I3.focusedWorkspace ? I3.focusedWorkspace.number : -1)

            readonly property bool isFocused: workspaces.usingHyprland
                ? modelData.id === focusedWindowId
                : modelData.number === focusedWindowId

            function getColor() {
                if (modelData.urgent) {
                    return Config.colors.urgent;
                }
                if (control.isFocused) {
                    return Config.colors.accent;
                }
                if (mouse.hovered) {
                    return Qt.rgba(1, 1, 1, 0.10);
                }
                return Qt.rgba(1, 1, 1, 0.045);
            }

            function getTextColor() {
                if (modelData.urgent || control.isFocused) {
                    return "#FFFFFF";
                }
                // Fixed light color rather than Config.colors.text: this
                // chip always sits on a dark glass background regardless
                // of theme, and a theme's text color may assume a light
                // base instead.
                return Qt.rgba(1, 1, 1, 0.75);
            }

            background: Rectangle {
                anchors.centerIn: parent
                radius: 7
                width: 26
                height: 26
                color: control.getColor()

                Behavior on color { ColorAnimation { duration: 100 } }
            }

            HoverHandler {
                id: mouse
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
