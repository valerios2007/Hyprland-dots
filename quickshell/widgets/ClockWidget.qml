import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

import ".."

Scope {
    id: clockScope

    property alias visible: clockWindow.visible

    // =========================================================
    // CUSTOMIZATION PARAMETERS
    // =========================================================
    property real scaleFactor: 1.3
    property int xPosition: 2260
    property int yPosition: 30
    // =========================================================

    property var currentTime: new Date()

    PanelWindow {
        id: clockWindow
        screen: Quickshell.screens[0]
        color: "transparent"

        // Pins window behind desktop apps
        WlrLayershell.layer: WlrLayer.Bottom

        anchors {
            top: true
            left: true
        }

        margins {
            top: clockScope.yPosition
            left: clockScope.xPosition
        }

        implicitWidth: Math.round(200 * clockScope.scaleFactor)
        implicitHeight: Math.round(250 * clockScope.scaleFactor)

        GlassCard {
            anchors.fill: parent
            scaleFactor: clockScope.scaleFactor
            showHeader: true
            headerIcon: "\u25CF"
            headerText: Qt.formatDate(clockScope.currentTime, "dddd, MMM d")
            // accentColor left unset — inherits the theme accent from GlassCard

            ColumnLayout {
                anchors.fill: parent
                spacing: Math.round(6 * clockScope.scaleFactor)

                // --- Analog Clock Face ---
                Canvas {
                    id: clockCanvas
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();

                        var width = clockCanvas.width;
                        var height = clockCanvas.height;
                        var centerX = width / 2;
                        var centerY = height / 2;
                        var radius = Math.min(centerX, centerY) - (6 * clockScope.scaleFactor);

                        if (radius <= 0) return;

                        // Theme accent + a lighter tint for the 12 o'clock tick
                        var accent = Config.colors.accent;
                        var accentLight = Qt.lighter(accent, 1.35);

                        // Faint outer ring
                        ctx.beginPath();
                        ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
                        ctx.strokeStyle = "rgba(255,255,255,0.12)";
                        ctx.lineWidth = 1;
                        ctx.stroke();

                        // Minute ticks (thin, faint)
                        for (var m = 0; m < 60; m++) {
                            if (m % 5 === 0) continue;
                            var mAngle = (m * 6) * Math.PI / 180;
                            var mInner = radius - (3 * clockScope.scaleFactor);
                            var x1 = centerX + mInner * Math.cos(mAngle);
                            var y1 = centerY + mInner * Math.sin(mAngle);
                            var x2 = centerX + radius * Math.cos(mAngle);
                            var y2 = centerY + radius * Math.sin(mAngle);
                            ctx.beginPath();
                            ctx.moveTo(x1, y1);
                            ctx.lineTo(x2, y2);
                            ctx.strokeStyle = "rgba(255,255,255,0.15)";
                            ctx.lineWidth = 1;
                            ctx.stroke();
                        }

                        // Hour ticks — theme accent on the 12, rounded
                        var tickLen = 7 * clockScope.scaleFactor;
                        ctx.lineCap = "round";
                        for (var h = 0; h < 12; h++) {
                            var hAngle = (h * 30) * Math.PI / 180;
                            var hInner = radius - tickLen;
                            var hx1 = centerX + hInner * Math.cos(hAngle);
                            var hy1 = centerY + hInner * Math.sin(hAngle);
                            var hx2 = centerX + radius * Math.cos(hAngle);
                            var hy2 = centerY + radius * Math.sin(hAngle);
                            ctx.beginPath();
                            ctx.moveTo(hx1, hy1);
                            ctx.lineTo(hx2, hy2);
                            ctx.strokeStyle = h === 0 ? accentLight : "rgba(255,255,255,0.55)";
                            ctx.lineWidth = Math.max(1.5, 2 * clockScope.scaleFactor);
                            ctx.stroke();
                        }

                        var date = clockScope.currentTime;
                        var hours = date.getHours() % 12;
                        var minutes = date.getMinutes();
                        var seconds = date.getSeconds();

                        var hourRad = ((hours + minutes / 60) * 30 - 90) * Math.PI / 180;
                        var minRad = ((minutes + seconds / 60) * 6 - 90) * Math.PI / 180;
                        var secRad = (seconds * 6 - 90) * Math.PI / 180;

                        function drawHand(angle, length, widthPx, color) {
                            ctx.save();
                            ctx.translate(centerX, centerY);
                            ctx.rotate(angle + Math.PI / 2);
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.moveTo(0, widthPx);
                            ctx.lineTo(0, -length);
                            ctx.strokeStyle = color;
                            ctx.lineWidth = widthPx;
                            ctx.stroke();
                            ctx.restore();
                        }

                        drawHand(hourRad, radius * 0.5, 3.2 * clockScope.scaleFactor, "#F5F5F7");
                        drawHand(minRad, radius * 0.75, 2.4 * clockScope.scaleFactor, "#F5F5F7");
                        drawHand(secRad, radius * 0.82, 1.2 * clockScope.scaleFactor, accent);

                        // Center hub
                        ctx.beginPath();
                        ctx.arc(centerX, centerY, 3 * clockScope.scaleFactor, 0, 2 * Math.PI);
                        ctx.fillStyle = accent;
                        ctx.fill();
                    }
                }

                // --- Digital time readout ---
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatTime(clockScope.currentTime, "h:mm AP")
                    color: "#F5F5F7"
                    font.family: "Inter"
                    font.pixelSize: Math.round(15 * clockScope.scaleFactor)
                    font.weight: Font.DemiBold
                }
            }
        }

        // Clock pulse timer (triggers repaints every 1000ms — this also
        // picks up theme accent changes within ~1s of switching themes)
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                clockScope.currentTime = new Date();
                clockCanvas.requestPaint();
            }
        }
    }
}
