import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import qs

// =====================================================================
// TrayMenu — macOS-glass renderer for a system tray icon's native
// context menu (DBusMenu, exposed by Quickshell as QsMenu). Used in
// place of the default QsMenuAnchor popup so tray menus match the rest
// of the shell instead of looking like a raw platform menu.
//
// USAGE (see SysTray.qml):
//
//   Popups.TrayMenu {
//       id: trayMenu
//       anchor.window: taskbar
//   }
//
//   MouseArea {
//       acceptedButtons: Qt.LeftButton | Qt.RightButton
//       onClicked: (mouse) => {
//           if (item.hasMenu) trayMenu.popup(item.menu, mouse.x, mouse.y);
//       }
//   }
//
// Supports separators, checkboxes/radio buttons, disabled items, and
// one level of submenus (flown out to the right on hover). Submenu
// positioning is computed manually since nested popups need coordinates
// relative to `anchor.window`, not the screen — flag it to me if it
// ever looks visually off on your setup and I'll adjust the math.
//
// NOTE: the submenu below is loaded via `Loader.source` (a file path)
// rather than instantiating the TrayMenu type directly, because QML
// treats a component referencing its own type — even lazily behind a
// Loader — as illegal recursion at compile time. Loading by path defers
// resolution to runtime instead, which sidesteps that check.
//
// NOTE: unlike ContextMenu, this component owns its own full-screen
// click-outside-to-dismiss catcher (dismissOverlay below), since tray
// menus aren't part of the taskbar's existing StartMenu/ThemeMenu/etc.
// popup-closing system. It sits at WlrLayer.Overlay behind the actual
// popup surface, so clicks on the menu itself still work normally
// (this mirrors the same technique Bar.qml uses for its own popups).
// =====================================================================
PopupWindow {
    id: root

    property QsMenuHandle menuHandle: null
    property int menuItemHeight: 28
    property int minWidth: 200

    color: "transparent"
    visible: false

    QsMenuOpener {
        id: opener
        menu: root.menuHandle
    }

    implicitWidth: Math.max(minWidth, contentColumn.implicitWidth + 20)
    implicitHeight: Math.max(menuItemHeight + 16, contentColumn.implicitHeight + 16)

    // Opens with its top-left corner at the given LOCAL coordinates
    // within anchor.window.
    function popup(handle, x, y) {
        root.menuHandle = handle;
        anchor.rect.x = x;
        anchor.rect.y = y;
        closeAnim.stop();
        root.visible = true;
        openAnim.start();
    }

    function dismiss() {
        if (!root.visible)
            return;
        if (submenuLoader.item)
            submenuLoader.item.dismiss();
        openAnim.stop();
        closeAnim.start();
    }

    // Full-screen invisible click-catcher so clicking anywhere outside
    // the menu closes it.
    PanelWindow {
        id: dismissOverlay
        screen: root.anchor.window ? root.anchor.window.screen : null
        color: "transparent"
        visible: root.visible

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dismiss()
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 12
        // Translucent glass, matching GlassCard's alpha rather than the
        // near-opaque backing this started with.
        color: Qt.rgba(Config.colors.base.r, Config.colors.base.g, Config.colors.base.b, 0.60)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        border.width: 1
        opacity: 0
        scale: 0.92
        transformOrigin: Item.TopLeft

        // faux drop shadow — same recipe as GlassCard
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
                model: opener.children

                delegate: Loader {
                    required property QsMenuEntry modelData
                    Layout.fillWidth: true
                    sourceComponent: modelData.isSeparator ? separatorComponent : itemComponent
                    property QsMenuEntry entry: modelData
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
            enabled: entry.enabled
            hoverEnabled: true

            Timer {
                id: submenuTimer
                interval: 180
                onTriggered: {
                    if (menuItem.hovered && entry.hasChildren)
                        menuItem.openSubmenu();
                }
            }

            onHoveredChanged: {
                if (hovered && entry.hasChildren)
                    submenuTimer.restart();
            }

            function openSubmenu() {
                submenuLoader.active = true;
                if (submenuLoader.item) {
                    // Position relative to THIS popup's anchor.window (not
                    // the screen): map to this window's local coords, then
                    // add root's own offset within anchor.window.
                    var localPos = menuItem.mapToItem(frame, menuItem.width - 4, 0);
                    submenuLoader.item.anchor.window = root.anchor.window;
                    submenuLoader.item.popup(entry, root.anchor.rect.x + localPos.x, root.anchor.rect.y + localPos.y);
                }
            }

            background: Rectangle {
                anchors.fill: parent
                radius: 7
                color: menuItem.hovered && menuItem.enabled ? Config.colors.accent : "transparent"
                Behavior on color { ColorAnimation { duration: 90 } }
            }

            contentItem: RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    visible: entry.buttonType !== QsMenuButtonType.None
                    text: entry.buttonType === QsMenuButtonType.RadioButton
                        ? (entry.checkState === Qt.Checked ? "\u25C9" : "\u25CB")
                        : (entry.checkState === Qt.Checked ? "\u2611" : "\u2610")
                    font.pixelSize: 13
                    color: menuItem.enabled ? "#F5F5F7" : Qt.rgba(1, 1, 1, 0.3)
                }

                Image {
                    visible: entry.icon !== "" && entry.buttonType === QsMenuButtonType.None
                    source: entry.icon
                    sourceSize.width: 16
                    sourceSize.height: 16
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                }

                Text {
                    Layout.fillWidth: true
                    text: entry.text
                    font.family: "Inter"
                    font.pixelSize: 13
                    color: menuItem.enabled ? "#F5F5F7" : Qt.rgba(1, 1, 1, 0.3)
                    elide: Text.ElideRight
                }

                Text {
                    visible: entry.hasChildren
                    text: "\u203A"
                    font.pixelSize: 13
                    color: Qt.rgba(1, 1, 1, 0.4)
                }
            }

            onClicked: {
                if (entry.hasChildren) {
                    openSubmenu();
                    return;
                }
                root.dismiss();
                entry.triggered();
            }
        }
    }

    // Lazily-instantiated submenu — loaded by file path rather than by
    // type, since a self-referencing type (even behind a Loader) is
    // rejected by QML as illegal recursion at compile time.
    Loader {
        id: submenuLoader
        active: false
        source: active ? "TrayMenu.qml" : ""
    }
}
