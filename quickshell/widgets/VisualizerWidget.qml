import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

import ".."

Scope {
    id: vizScope

    property alias visible: vizWindow.visible

    // =========================================================
    // CUSTOMIZATION PARAMETERS
    // =========================================================
    property real scaleFactor: 1.3
    property int xPosition: 2070
    property int yPosition: 400
    // =========================================================

    // 32 frequency bars
    property var barValues: []

    // CAVA process emitting 32 bars with tuned frequency spread
    Process {
        id: cavaProcess
        command: [
            "bash", "-c",
            "cava -p <(echo -e '[general]\nbars = 32\nlower_cutoff_freq = 50\nhigher_cutoff_freq = 10000\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = 100\nbar_delimiter = 59')"
        ]
        running: true

        stdout: SplitParser {
            onRead: data => {
                var cleanData = data.trim();
                if (!cleanData) return;

                var parts = cleanData.split(";");
                // Match the 32 bar count
                if (parts.length >= 32) {
                    var newValues = [];
                    for (var i = 0; i < 32; i++) {
                        var val = parseInt(parts[i]) || 0;
                        newValues.push(Math.min(1.0, Math.max(0.0, val / 100.0)));
                    }
                    vizScope.barValues = newValues;
                    vizCanvas.requestPaint();
                }
            }
        }
    }

    PanelWindow {
        id: vizWindow
        screen: Quickshell.screens[0]
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Bottom

        anchors {
            top: true
            left: true
        }

        margins {
            top: vizScope.yPosition
            left: vizScope.xPosition
        }

        implicitWidth: 450
        implicitHeight: 200

        GlassCard {
            id: vizCard
            anchors.fill: parent
            scaleFactor: vizScope.scaleFactor
            showHeader: true
            headerIcon: "\u266B"
            headerText: "Visualizer"
            // accentColor left unset — inherits the theme accent from GlassCard

            Canvas {
                id: vizCanvas
                anchors.fill: parent

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();

                    var w = vizCanvas.width;
                    var h = vizCanvas.height;
                    var numBars = 32;
                    var barGap = Math.max(2, Math.round(3 * vizScope.scaleFactor));
                    var barWidth = (w - (barGap * (numBars - 1))) / numBars;
                    var cornerRadius = Math.min(barWidth / 2, 4 * vizScope.scaleFactor);

                    // Theme accent, deepening toward the base and lightening
                    // toward the tip of each bar
                    var accent = vizCard.accentColor;
                    var accentDeep = Qt.darker(accent, 1.2);
                    var accentLight = Qt.lighter(accent, 1.6);

                    function roundedTopRect(x, y, width, height, r) {
                        r = Math.min(r, width / 2, height / 2);
                        ctx.beginPath();
                        ctx.moveTo(x, y + height);
                        ctx.lineTo(x, y + r);
                        ctx.arcTo(x, y, x + r, y, r);
                        ctx.lineTo(x + width - r, y);
                        ctx.arcTo(x + width, y, x + width, y + r, r);
                        ctx.lineTo(x + width, y + height);
                        ctx.closePath();
                    }

                    for (var b = 0; b < numBars; b++) {
                        var val = vizScope.barValues[b] || 0.02;
                        var barHeight = Math.max(3 * vizScope.scaleFactor, val * h);
                        var x = b * (barWidth + barGap);
                        var y = h - barHeight;

                        var grad = ctx.createLinearGradient(0, h, 0, 0);
                        grad.addColorStop(0.0, accentDeep);
                        grad.addColorStop(1.0, accentLight);

                        ctx.fillStyle = grad;
                        roundedTopRect(x, y, barWidth, barHeight, cornerRadius);
                        ctx.fill();
                    }
                }
            }
        }
    }
}
