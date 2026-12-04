import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import qs

// =====================================================================
// ContextMenu — reusable macOS-style right-click menu.
//
// USAGE:
//
//   Popups.ContextMenu {
//       id: myMenu
//       anchor.window: someWindow   // the PanelWindow/Window this menu
//                                    // should pop up over — required,
//                                    // same as any other Quickshell popup
//       model: [
//           { label: "Reload", icon: "\ue5d5", action: function() { doReload(); } },
//           { separator: true },
//           { label: "Rename", icon: "\ue3c9", shortcut: "⌘R", action: function() { doRename(); } },
//           { label: "Delete", icon: "\ue872", destructive: true, action: function() { doDelete(); } },
//           { label: "Unavailable", disabled: true }
//       ]
//   }
//
//   MouseArea {
//       anchors.fill: parent
//       acceptedButtons: Qt.RightButton
//       onClicked: (mouse) => myMenu.popup(mouse.x, mouse.y)
//   }
//
// Each model entry is one of:
//   { separator: true }
//   { label, icon?, shortcut?, destructive?, disabled?, action? }
//
// NOTE ON DISMISSAL: like the other popups in this shell (StartMenu,
// ThemeMenu, etc.), this component does not draw its own full-screen
// "click outside to close" catcher, since that overlay already exists
// once per screen in Bar.qml. If you're using this menu somewhere that
// doesn't already have such an overlay, add a MouseArea behind it that
// calls myMenu.dismiss() on click, and call myMenu.dismiss() on Escape.
// =====================================================================
PopupWindow {
    id: root

    property var model: []
    property int menuItemHeight: 30
    property int minWidth: 190

    implicitWidth: Math.max(minWidth, contentColumn.implicitWidth + 20)
    implicitHeight: contentColumn.implicitHeight + 16
    color: "transparent"
    visible: false

    // Opens the menu with its top-left corner at the given LOCAL
    // coordinates within anchor.window (e.g. mouse.x / mouse.y from a
    // right-click handler).
    function popup(x, y) {
        anchor.rect.x = x;
        anchor.rect.y = y;
        closeAnim.stop();
        root.visible = true;
        openAnim.start();
    }

    function dismiss() {
        if (!root.visible)
            return;
        openAnim.stop();
        closeAnim.start();
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 12
        color: Qt.rgba(Config.colors.base.r, Config.colors.base.g, Config.colors.base.b, 0.94)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        border.width: 1
        opacity: 0
        scale: 0.92
        transformOrigin: Item.TopLeft

        // faux drop shadow — same recipe as GlassCard, kept visually
        // consistent with the rest of the shell
        Repeater {
            model: 5
            Rectangle {
                anchors.fill: parent
                anchors.margins: -(index * 3)
                radius: frame.radius + (index * 3)
                color: "#000000"
                opacity: 0.05 - (index * 0.008)
                y: 2 + index
                z: -1
            }
        }

        ColumnLayout {
            id: contentColumn
            anchors.fill: parent
            anchors.margins: 6
            spacing: 2

            Repeater {
                model: root.model

                delegate: Loader {
                    Layout.fillWidth: true
                    property var itemData: modelData
                    sourceComponent: itemData.separator ? separatorComponent : itemComponent
                }
            }
        }

        ParallelAnimation {
            id: openAnim
            OpacityAnimator { target: frame; from: 0; to: 1; duration: 130; easing.type: Easing.OutCubic }
            NumberAnimation { target: frame; property: "scale"; from: 0.92; to: 1.0; duration: 150; easing.type: Easing.OutBack; easing.overshoot: 4 }
        }

        SequentialAnimation {
            id: closeAnim
            ParallelAnimation {
                OpacityAnimator { target: frame; from: 1; to: 0; duration: 90; easing.type: Easing.InQuad }
                NumberAnimation { target: frame; property: "scale"; from: 1.0; to: 0.94; duration: 90; easing.type: Easing.InQuad }
            }
            ScriptAction { script: root.visible = false }
        }
    }

    Component {
        id: separatorComponent
        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            height: 1
            color: Qt.rgba(1, 1, 1, 0.08)
        }
    }

    Component {
        id: itemComponent
        Button {
            id: menuItem
            Layout.fillWidth: true
            implicitHeight: root.menuItemHeight
            enabled: !itemData.disabled

            function labelColor() {
                if (!menuItem.enabled) return Qt.rgba(1, 1, 1, 0.28);
                if (itemData.destructive) return menuItem.hovered ? "#FFFFFF" : "#FF6B60";
                return "#F5F5F7";
            }

            background: Rectangle {
                anchors.fill: parent
                radius: 7
                color: menuItem.hovered && menuItem.enabled
                    ? (itemData.destructive ? "#FF453A" : Config.colors.accent)
                    : "transparent"
                Behavior on color { ColorAnimation { duration: 90 } }
            }

            contentItem: RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    visible: (itemData.icon || "") !== ""
                    text: itemData.icon || ""
                    font.family: iconFont.name
                    font.pixelSize: 15
                    color: menuItem.labelColor()
                }

                Text {
                    Layout.fillWidth: true
                    text: itemData.label || ""
                    font.family: "Inter"
                    font.pixelSize: 13
                    color: menuItem.labelColor()
                    elide: Text.ElideRight
                }

                Text {
                    visible: (itemData.shortcut || "") !== ""
                    text: itemData.shortcut || ""
                    font.family: "Inter"
                    font.pixelSize: 11
                    color: Qt.rgba(1, 1, 1, 0.35)
                }
            }

            onClicked: {
                root.dismiss();
                if (itemData.action)
                    itemData.action();
            }
        }
    }
}
