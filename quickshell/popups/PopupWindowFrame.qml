import QtQuick
import QtQuick.Layouts

import qs

// =====================================================================
// PopupWindowFrame — shared macOS-style title row for popup windows.
//
// Each popup draws its own translucent glass "frame" Rectangle (radius
// + background + border) as the outer window shape. This component
// sits inside that frame and only draws the small title row — an icon,
// a label, and a hairline divider underneath — matching the header
// style used across the desktop widgets (GlassCard).
//
// Children declared inside a PopupWindowFrame instance are normal
// children of this Item; the existing popups already position their
// own content manually via `anchors.fill: <frameId>` plus a top
// margin, so no special content-forwarding is needed here.
// =====================================================================
Item {
    id: root
    anchors.fill: parent

    property string windowTitle: ""
    property string windowTitleIcon: ""
    // Kept for API compatibility with existing call sites (previously
    // used to size a decorative Win3.1 title-bar stripe pattern).
    // Unused in the glass redesign — flat title bars don't need it.
    property real windowTitleDecorationWidth: 0

    readonly property int titleBarHeight: 30

    Item {
        id: titleBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.titleBarHeight

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 8

            Text {
                visible: root.windowTitleIcon !== ""
                text: root.windowTitleIcon
                font.family: iconFont.name
                font.pixelSize: 15
                color: Config.colors.accent
            }

            Text {
                text: root.windowTitle
                font.family: "Inter"
                font.pixelSize: 12
                font.letterSpacing: 0.4
                font.bold: true
                color: "#F5F5F7"
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }

        // Hairline divider under the title row
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Qt.rgba(1, 1, 1, 0.08)
        }
    }
}
