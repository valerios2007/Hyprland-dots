import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

import ".."
import "../popups" as Popups

Scope {
    // Taskbar variants, one taskbar per screen.
    Variants {
        model: Quickshell.screens
        Item {
            id: root
            required property var modelData
            property int currentPopup: Config.SystemPopup.None

            PanelWindow {
                id: taskbar
                screen: root.modelData
                WlrLayershell.layer: WlrLayer.Bottom
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

                anchors {
                    top: true
                    left: true
                    right: true
                }
                implicitHeight: 45

                /*=== Taskbar Background — flat translucent glass, no bevel ===*/
                color: "transparent"
                Item {
                    id: taskbarBackground
                    anchors.fill: parent

                    Rectangle {
                        id: barBackground
                        anchors.fill: parent
                        color: Qt.rgba(Config.colors.base.r, Config.colors.base.g, Config.colors.base.b, 0.72)
                        radius: 0

                        // subtle top glass sheen
                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: parent.height * 0.6
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.05) }
                                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
                            }
                        }

                        // bottom hairline instead of a bevel
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: Qt.rgba(1, 1, 1, 0.08)
                        }
                    }
                }

                /*=== Workspaces & Background ===*/
                Item {
                    id: test2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    height: parent.height - 8

                    anchors.leftMargin: 11
                    width: workspaces.width + 5

                    Rectangle {
                        id: background2
                        anchors.fill: test2
                        anchors.bottomMargin: -2
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.045)
                    }

                    Workspaces {
                        id: workspaces
                        anchors.leftMargin: 2
                        anchors.rightMargin: 0
                    }
                }

                /*=== StartMenu & Popup Handlers ===*/
                Popups.StartMenu {
                    id: startMenu
                    menuWidth: workspaces.width + startmenuButton.width
                    closeCallback: function() { taskbar.closeAllPopups(true); }
                }
                Popups.ThemeMenu {
                    id: themeMenu
                    menuWidth: workspaces.width + startmenuButton.width + themeMenuButton.width
                }
                Popups.WallpaperMenu {
                    id: wallpaperMenu
                    menuWidth: workspaces.width + startmenuButton.width + themeMenuButton.width + wallpaperMenuButton.width
                    closeCallback: function() { taskbar.closeAllPopups(true); }
                }
                Popups.AppLauncher {
                    id: appLauncher
                    closeCallback: function() { taskbar.closeAllPopups(true); }
                    menuWidth: taskbar.width / 2
                    popupWidth: 500
                    screenHeight: modelData.height
                }

                function closeAllPopups(fromChild) {
                    var popup = root.currentPopup;
                    root.currentPopup = Config.SystemPopup.None;

                    if (!fromChild) {
                        switch (popup) {
                        case Config.SystemPopup.Startmenu:
                            startMenu.closeStartMenu();
                            break;
                        case Config.SystemPopup.ThemePicker:
                            themeMenu.closeThemeMenu();
                            break;
                        case Config.SystemPopup.WallpaperPicker:
                            wallpaperMenu.closeWallpaperMenu();
                            break;
                        case Config.SystemPopup.AppLauncher:
                            appLauncher.closeAppLauncher();
                            break;
                        }
                    }
                }
                TaskbarButton {
                    id: startmenuButton
                    width: 30
                    height: 30
                    isToggled: root.currentPopup === Config.SystemPopup.Startmenu
                    anchors.left: test2.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 15
                    onClicked: {
                        if (root.currentPopup === Config.SystemPopup.None) {
                            root.currentPopup = Config.SystemPopup.Startmenu;
                            startMenu.openStartMenu();
                        } else {
                            taskbar.closeAllPopups(false);
                        }
                    }
                }

                TaskbarButton {
                    id: themeMenuButton
                    width: 30
                    height: 30
                    isToggled: root.currentPopup === Config.SystemPopup.ThemePicker
                    iconFontValue: "\ue3ae"
                    anchors.left: startmenuButton.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 10
                    onClicked: {
                        if (root.currentPopup === Config.SystemPopup.None) {
                            root.currentPopup = Config.SystemPopup.ThemePicker;
                            themeMenu.openThemeMenu();
                        } else {
                            taskbar.closeAllPopups(false);
                        }
                    }
                }

                TaskbarButton {
                    id: wallpaperMenuButton
                    width: 30
                    height: 30
                    isToggled: root.currentPopup === Config.SystemPopup.WallpaperPicker
                    iconFontValue: "\ue3b6" // Image/Wallpaper Icon
                    anchors.left: themeMenuButton.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 10
                    onClicked: {
                        if (root.currentPopup === Config.SystemPopup.None) {
                            root.currentPopup = Config.SystemPopup.WallpaperPicker;
                            wallpaperMenu.openWallpaperMenu();
                        } else {
                            taskbar.closeAllPopups(false);
                        }
                    }
                }
                TaskbarButton {
                    id: appLauncherButton
                    width: 30
                    height: 30
                    isToggled: root.currentPopup === Config.SystemPopup.AppLauncher
                    iconFontValue: "\ue8b6"
                    anchors.centerIn: parent
                    onClicked: {
                        if (root.currentPopup === Config.SystemPopup.None) {
                            root.currentPopup = Config.SystemPopup.AppLauncher;
                            appLauncher.openAppLauncher();
                        } else {
                            taskbar.closeAllPopups(false);
                        }
                    }
                }

                Scope {
                    id: appLauncherIpc
                    property string screenName: taskbar.screen.name
                    IpcHandler {
                        target: "appLauncher_" + appLauncherIpc.screenName
                        function toggleAppLauncher() {
                            if (root.currentPopup === Config.SystemPopup.None) {
                                root.currentPopup = Config.SystemPopup.AppLauncher;
                                appLauncher.openAppLauncher();
                            } else {
                                taskbar.closeAllPopups(false);
                            }
                        }
                    }
                }

                /*=== System Tray & Clock ===*/
                Item {
                    id: test
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    height: parent.height - 8
                    width: sysTray.width + 18

                    Rectangle {
                        id: background
                        anchors.fill: test
                        anchors.bottomMargin: -2
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.045)
                    }

                    SysTray {
                        id: sysTray
                    }
                }
            }

            /*=== POPUP CLOSING PANEL ===*/
            PanelWindow {
                id: overlay
                screen: root.modelData
                color: "transparent"

                // Crucial: Only request layer overlay when a popup is actively open
                WlrLayershell.layer: root.currentPopup !== Config.SystemPopup.None ? WlrLayer.Overlay : WlrLayer.Background
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                visible: root.currentPopup !== Config.SystemPopup.None
                exclusionMode: ExclusionMode.Ignore

                MouseArea {
                    anchors.fill: parent
                    onClicked: taskbar.closeAllPopups(false)
                 }
            }
        }
    }
}
