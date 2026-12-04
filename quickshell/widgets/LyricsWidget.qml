import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import ".."

Scope {
    id: lyricsScope

    property alias visible: lyricsWindow.visible

    // Desktop placement coordinates
    property int xPosition: 1920
    property int yPosition: 30
    property real scaleFactor: 1.0

    property string currentTitle: ""
    property string currentArtist: ""
    property string lyricsText: "Loading..."
    property bool isLoading: false

    PanelWindow {
        id: lyricsWindow
        screen: Quickshell.screens[0]
        color: "transparent"

        // Pins window behind desktop apps (matching ClockWidget structure)
        WlrLayershell.layer: WlrLayer.Bottom

        anchors {
            top: true
            left: true
        }

        margins {
            top: lyricsScope.yPosition
            left: lyricsScope.xPosition
        }

        implicitWidth: 320
        implicitHeight: 325

        // Track metadata monitoring via playerctl
        Process {
            id: trackInfoProc
            command: ["sh", "-c", "playerctl -p spotify metadata --format '{{title}}|||{{artist}}' 2>/dev/null"]
            running: true
            stdout: SplitParser {
                onRead: data => {
                    let parts = data.trim().split("|||");
                    if (parts.length === 2 && parts[0] !== "") {
                        let cleanTitle = parts[0];
                        let cleanArtist = parts[1];

                        if (lyricsScope.currentTitle !== cleanTitle || lyricsScope.currentArtist !== cleanArtist) {
                            lyricsScope.currentTitle = cleanTitle;
                            lyricsScope.currentArtist = cleanArtist;
                            lyricsScope.lyricsText = "Fetching lyrics...";
                            lyricsFetcher.running = true;
                        }
                    } else {
                        lyricsScope.currentTitle = "Nothing Playing";
                        lyricsScope.currentArtist = "Spotify";
                        lyricsScope.lyricsText = "Play a track on Spotify to load lyrics.";
                    }
                }
            }
        }

        Timer {
            interval: 2000
            running: true
            repeat: true
            onTriggered: trackInfoProc.running = true
        }

        // Direct search against LRCLIB
        Process {
            id: lyricsFetcher
            command: [
                "sh", "-c",
                "curl -sG --data-urlencode \"track_name=" + lyricsScope.currentTitle + "\" --data-urlencode \"artist_name=" + lyricsScope.currentArtist + "\" \"https://lrclib.net/api/get\" | jq -r '.plainLyrics // .syncedLyrics // empty'"
            ]
            running: false

            property string buffer: ""
            onStarted: {
                lyricsScope.isLoading = true;
                buffer = "";
            }
            stdout: SplitParser {
                onRead: data => {
                    lyricsFetcher.buffer += data + "\n";
                }
            }
            onExited: {
                if (lyricsFetcher.buffer.trim() !== "") {
                    lyricsScope.lyricsText = lyricsFetcher.buffer.trim();
                    lyricsScope.isLoading = false;
                } else {
                    fallbackFetcher.running = true;
                }
            }
        }

        // Fallback search against LRCLIB
        Process {
            id: fallbackFetcher
            command: [
                "sh", "-c",
                "curl -sG --data-urlencode \"q=" + lyricsScope.currentTitle + " " + lyricsScope.currentArtist + "\" \"https://lrclib.net/api/search\" | jq -r '.[0].plainLyrics // .[0].syncedLyrics // \"Lyrics not found on LRCLIB.\"' "
            ]
            running: false

            property string buffer: ""
            onStarted: buffer = ""
            stdout: SplitParser {
                onRead: data => {
                    fallbackFetcher.buffer += data + "\n";
                }
            }
            onExited: {
                lyricsScope.lyricsText = fallbackFetcher.buffer.trim() !== "" ? fallbackFetcher.buffer.trim() : "Lyrics not found.";
                lyricsScope.isLoading = false;
            }
        }

        GlassCard {
            anchors.fill: parent
            scaleFactor: lyricsScope.scaleFactor
            showHeader: true
            headerIcon: "\u266A"
            headerText: "Now Playing"
            // accentColor left unset — inherits the theme accent from GlassCard

            ColumnLayout {
                anchors.fill: parent
                spacing: 4

                // --- Track / artist ---
                Text {
                    Layout.fillWidth: true
                    text: lyricsScope.currentTitle !== "" ? lyricsScope.currentTitle : "Nothing Playing"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: "#F5F5F7"
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 8
                    text: lyricsScope.currentArtist !== "" ? lyricsScope.currentArtist : "Spotify"
                    font.family: "Inter"
                    font.pixelSize: 12
                    color: "#98989D"
                    elide: Text.ElideRight
                }

                // --- Hairline divider ---
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Qt.rgba(1, 1, 1, 0.08)
                }

                // --- Lyrics text area ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.topMargin: 8
                    radius: 10
                    color: Qt.rgba(1, 1, 1, 0.035)
                    border.color: Qt.rgba(1, 1, 1, 0.06)
                    border.width: 1

                    ScrollView {
                        anchors.fill: parent
                        anchors.margins: 10
                        clip: true

                        Text {
                            width: parent.width - 6
                            text: lyricsScope.isLoading ? "Loading lyrics…" : lyricsScope.lyricsText
                            font.family: "Inter"
                            font.pixelSize: 12
                            color: "#D1D1D6"
                            wrapMode: Text.WordWrap
                            lineHeight: 1.35
                        }
                    }
                }
            }
        }
    }
}
