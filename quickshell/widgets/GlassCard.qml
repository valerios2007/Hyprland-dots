import QtQuick
import QtQuick.Layouts

import qs

// =============================================================
// GlassCard — shared macOS-style translucent rounded container
// Used by ClockWidget, LyricsWidget, SystemStatsWidget and
// VisualizerWidget so all four widgets share one visual language.
// =============================================================
Item {
    id: card

    // Put child content here (default property, see below)
    default property alias content: contentArea.data

    property real scaleFactor: 1.0
    property real cardRadius: Math.round(18 * scaleFactor)

    // Optional small header row ("SYSTEM", "NOW PLAYING", etc.)
    property bool showHeader: true
    property string headerIcon: ""
    property string headerText: ""

    // Background tint — dark glass by default, override per-widget if needed
    property color bgColor: Qt.rgba(0.11, 0.11, 0.13, 0.60)
    property color borderColor: Qt.rgba(1, 1, 1, 0.10)

    // Accent used by header icon / hairline — defaults to the selected
    // theme's accent color so widgets stay in sync with the taskbar.
    // Individual widgets can still override this if needed.
    property color accentColor: Config.colors.accent

    // --- Soft faux drop-shadow (stacked, avoids GraphicalEffects dependency) ---
    Repeater {
        model: 5
        Rectangle {
            anchors.fill: parent
            anchors.margins: -(index * 3)
            radius: card.cardRadius + (index * 3)
            color: "#000000"
            opacity: 0.05 - (index * 0.008)
            y: 2 + index
        }
    }

    // --- Glass surface ---
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: card.cardRadius
        color: card.bgColor
        border.color: card.borderColor
        border.width: 1

        // subtle top glass sheen
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height * 0.55
            radius: card.cardRadius
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.06) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Math.round(14 * card.scaleFactor)
            spacing: Math.round(8 * card.scaleFactor)

            RowLayout {
                visible: card.showHeader
                Layout.fillWidth: true
                spacing: 6

                Text {
                    visible: card.headerIcon !== ""
                    text: card.headerIcon
                    color: card.accentColor
                    font.pixelSize: Math.round(12 * card.scaleFactor)
                    font.bold: true
                }

                Text {
                    text: card.headerText
                    color: "#98989D"
                    font.family: "Inter"
                    font.pixelSize: Math.round(10.5 * card.scaleFactor)
                    font.letterSpacing: 1.2
                    font.capitalization: Font.AllUppercase
                    font.bold: true
                    Layout.fillWidth: true
                }
            }

            Item {
                id: contentArea
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
