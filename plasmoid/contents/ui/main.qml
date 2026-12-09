import QtQuick 2.15
import QtQuick.Effects
import QtQuick.Layouts 1.3
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core as PlasmaCore
import "components" as Components

PlasmoidItem {
    id: root
    opacity: Plasmoid.configuration.widgetOpacity / 100
    visible: !Plasmoid.configuration.hideWhenNoMusic || musicPlaying
    property bool musicPlaying: false
    property bool lyricsShortcutHidden: false
    readonly property bool lyricsEnabled:
        Plasmoid.configuration.showLyrics && !lyricsShortcutHidden
    readonly property int widgetPadding: Plasmoid.configuration.widgetPadding
    readonly property int verticalPadding: Plasmoid.configuration.verticalPadding
    readonly property int widgetPosition: {
        var position = Plasmoid.configuration.widgetPosition
        if (position === "top") return Qt.AlignTop
        if (position === "bottom") return Qt.AlignBottom
        return Qt.AlignVCenter
    }
    property string pendingDisplayText: ""
    property string pendingPreviousText: ""
    property string pendingNextText: ""
    property real songProgress: 0
    property bool metadataFallback: false

    readonly property int lyricAlignmentValue: {
        var alignment = Plasmoid.configuration.lyricAlignment
        if (alignment === "left") return Text.AlignLeft
        if (alignment === "right") return Text.AlignRight
        return Text.AlignHCenter
    }

    readonly property bool metadataMarqueeActive:
        metadataFallback && lyricLabel.implicitWidth > lyricViewport.width

    readonly property real metadataOverflow:
        Math.max(0, lyricLabel.implicitWidth - lyricViewport.width)

    readonly property real metadataScrollFrom:
        Plasmoid.configuration.metadataScrollDirection === "left-to-right"
            ? -metadataOverflow : 0

    readonly property real metadataScrollTo:
        Plasmoid.configuration.metadataScrollDirection === "left-to-right"
            ? 0 : -metadataOverflow

    readonly property int desiredWidgetWidth: {
        var mode = Plasmoid.configuration.widgetWidthMode

        if (mode === "compact") return 200
        if (mode === "wide") return 400
        if (mode === "extra-wide") return 500
        if (mode === "auto")
            return Math.min(700, Math.max(400, lyricLabel.implicitWidth + 48))

        return 400
    }

    readonly property int effectiveLineCount: {
        var mode = Plasmoid.configuration.lyricDisplayMode
        var fontSize = Plasmoid.configuration.lyricFontSize
        var twoLineHeight = Math.max(36, fontSize * 3.3)
        var threeLineHeight = Math.max(54, fontSize * 5)

        if (mode === "three" && height >= threeLineHeight)
            return 3

        if ((mode === "two" || mode === "three") && height >= twoLineHeight)
            return 2

        return 1
    }

    Layout.minimumWidth: 100
    Layout.preferredWidth: desiredWidgetWidth
    Layout.maximumWidth: 700
    Layout.minimumHeight: 32
    Layout.preferredHeight: 40
    Layout.maximumHeight: 60

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Refresh Lyrics"
            icon.name: "view-refresh"
            shortcut: "Ctrl+R"
            onTriggered: root.refreshLyrics()
        },
        PlasmaCore.Action {
            text: root.lyricsShortcutHidden
                ? "Show Lyrics" : "Hide Lyrics"
            icon.name: "format-text"
            shortcut: "Ctrl+Shift+L"
            onTriggered: root.lyricsShortcutHidden =
                !root.lyricsShortcutHidden
        }
    ]

    function refreshLyrics() {
        var xhr = new XMLHttpRequest()
        xhr.open("POST", "http://127.0.0.1:5000/lyrics/refresh", true)
        xhr.send()
    }

    function updateDisplay(data) {
        var track = data.track || {}
        musicPlaying = !!track.player && !!track.title
            && data.status !== "idle" && data.status !== "paused"
        var duration = Number(track.duration) || 0
        var position = Number(track.position) || 0

        songProgress = duration > 0
            ? Math.max(0, Math.min(1, position / duration))
            : 0

        var metadata = []
        var isMetadataFallback = false

        if (Plasmoid.configuration.showTitle && track.title)
            metadata.push(track.title)

        if (Plasmoid.configuration.showArtist && track.artist)
            metadata.push(track.artist)

        if (Plasmoid.configuration.showAlbum && track.album)
            metadata.push(track.album)

        var lyrics = data.lyrics || []
        var index = data.current_index
        var current = root.lyricsEnabled
                    ? (data.current_lyric || "") : ""

        if (root.lyricsEnabled && !current) {
            var status = data.status || "idle"

            if (status === "not_found" || status === "available") {
                isMetadataFallback = true
                metadata = []
                if (track.title)
                    metadata.push(track.title)
                if (track.artist)
                    metadata.push(track.artist)
                current = ""
            }
            else if (status === "searching")
                current = "Searching for lyrics..."
            else if (status === "paused")
                current = "Playback paused"
            else if (status === "error")
                current = "Couldn't load lyrics"
            else if (status === "available")
                current = "Waiting for lyrics..."
            else
                current = "Waiting for music..."
        }

        var previous = ""
        var next = ""

        if (root.lyricsEnabled && index >= 0) {
            if (index > 0)
                previous = lyrics[index - 1] || ""

            if (index + 1 < lyrics.length)
                next = lyrics[index + 1] || ""
        }

        if (metadata.length > 0 && current)
            current = metadata.join("  •  ") + "  •  " + current
        else if (metadata.length > 0)
            current = metadata.join("  •  ")

        metadataFallback = isMetadataFallback

        if (previous !== previousLyricLabel.text
                || current !== lyricLabel.text
                || next !== nextLyricLabel.text) {
            pendingPreviousText = previous
            pendingDisplayText = current
            pendingNextText = next
            lyricTransition.restart()
        }
    }

    HoverHandler {
        id: widgetHover
    }

    Rectangle {
        id: widgetBackground
        anchors.fill: parent
        z: -1
        visible: Plasmoid.configuration.showWidgetBackground
        color: Plasmoid.configuration.widgetBackgroundColor || "#1e1e2e"
        opacity: Plasmoid.configuration.widgetBackgroundOpacity / 100
        radius: Plasmoid.configuration.widgetBackgroundRadius
    }

    Components.SongProgressBar {
        progress: root.songProgress
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.widgetPadding
        anchors.rightMargin: root.widgetPadding
        anchors.topMargin: root.verticalPadding
        anchors.bottomMargin: root.verticalPadding
        spacing: 0

        ColumnLayout {
            id: lyricColumn
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.maximumWidth: 500
            spacing: 0

            PlasmaComponents.Label {
                id: previousLyricLabel
                text: ""
                visible: root.effectiveLineCount >= 2
                Layout.fillWidth: true
                horizontalAlignment: root.lyricAlignmentValue
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pointSize: Plasmoid.configuration.lyricFontSize
                  font.family: Plasmoid.configuration.lyricFontFamily
                  font.weight: Plasmoid.configuration.lyricFontWeight
                  font.italic: Plasmoid.configuration.lyricFontItalic
                  font.underline: Plasmoid.configuration.lyricTextDecoration === "underline"
                  font.overline: Plasmoid.configuration.lyricTextDecoration === "overline"
                  font.strikeout: Plasmoid.configuration.lyricTextDecoration === "strikethrough"
                color: Plasmoid.configuration.lyricTextColor
                opacity: Plasmoid.configuration.previousLyricOpacity / 100
            }

            Item {
                id: lyricViewport
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Rectangle {

                    id: activeLyricHighlight

                    z: -3

                    anchors.fill: lyricLabel

                    radius: Plasmoid.configuration.activeLyricHighlightRadius

                    color: Plasmoid.configuration.activeLyricHighlightColor

                    opacity: Plasmoid.configuration.activeLyricHighlightOpacity / 100

                    visible: Plasmoid.configuration.activeLyricHighlightEnabled

                }


                Text {
                    id: lyricLabel
                    text: ""
                    height: parent.height
                    width: root.metadataMarqueeActive
                        ? implicitWidth : parent.width
                    x: root.metadataMarqueeActive ? metadataMarquee.currentX : 0
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.metadataMarqueeActive
                        ? Text.AlignLeft : root.lyricAlignmentValue
                    wrapMode: Text.NoWrap
                    elide: Text.ElideNone
                    font.pointSize: Plasmoid.configuration.lyricFontSize
                  font.family: Plasmoid.configuration.lyricFontFamily
                  font.weight: Plasmoid.configuration.lyricFontWeight
                  font.italic: Plasmoid.configuration.lyricFontItalic
                  font.underline: Plasmoid.configuration.lyricTextDecoration === "underline"
                  font.overline: Plasmoid.configuration.lyricTextDecoration === "overline"
                  font.strikeout: Plasmoid.configuration.lyricTextDecoration === "strikethrough"
                  font.letterSpacing: Plasmoid.configuration.lyricLetterSpacing
                      color: Plasmoid.configuration.lyricTextColor
                }

                MultiEffect {
                    id: lyricGlowEffect
                    z: -2
                    anchors.fill: lyricLabel
                    source: lyricLabel
                    visible: Plasmoid.configuration.lyricGlowEnabled
                             && Plasmoid.configuration.lyricGlowIntensity > 0
                    shadowEnabled: true
                    shadowColor: Plasmoid.configuration.lyricGlowColor
                    shadowBlur: Plasmoid.configuration.lyricGlowIntensity / 20
                    shadowOpacity: 0.9
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                }

                MultiEffect {
                    id: lyricShadowEffect
                    z: -1
                    anchors.fill: lyricLabel
                    source: lyricLabel
                    visible: Plasmoid.configuration.lyricShadowEnabled
                    shadowEnabled: true
                    shadowColor: Plasmoid.configuration.lyricShadowColor
                    shadowBlur: Plasmoid.configuration.lyricShadowBlur / 20
                    shadowOpacity: 0.9
                    shadowHorizontalOffset: Plasmoid.configuration.lyricShadowX
                    shadowVerticalOffset: Plasmoid.configuration.lyricShadowY
                }

            }

            PlasmaComponents.Label {
                id: nextLyricLabel
                text: ""
                visible: root.effectiveLineCount >= 3
                Layout.fillWidth: true
                horizontalAlignment: root.lyricAlignmentValue
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pointSize: Plasmoid.configuration.lyricFontSize
                  font.family: Plasmoid.configuration.lyricFontFamily
                  font.weight: Plasmoid.configuration.lyricFontWeight
                  font.italic: Plasmoid.configuration.lyricFontItalic
                  font.underline: Plasmoid.configuration.lyricTextDecoration === "underline"
                  font.overline: Plasmoid.configuration.lyricTextDecoration === "overline"
                  font.strikeout: Plasmoid.configuration.lyricTextDecoration === "strikethrough"
                color: Plasmoid.configuration.lyricTextColor
                opacity: Plasmoid.configuration.nextLyricOpacity / 100
            }
        }

        PlasmaComponents.ToolButton {
            id: refreshButton
            icon.name: "view-refresh"
            visible: widgetHover.hovered
            opacity: visible ? 1 : 0

            onClicked: root.refreshLyrics()

            Layout.alignment: root.widgetPosition
            Layout.preferredWidth: Math.max(20, Math.min(30, root.height * 0.75))
            Layout.preferredHeight: Math.max(20, Math.min(30, root.height * 0.75))

            icon.width: Math.max(12, Math.min(18, height * 0.55))
            icon.height: icon.width

            background: Rectangle {
                radius: width / 2
                color: refreshButton.hovered ? "#2563eb" : "#1d4ed8"
                border.width: 1
                border.color: "#60a5fa"
            }
        }

    }

    SequentialAnimation {
        id: metadataMarquee
        property real currentX: root.metadataScrollFrom
        loops: Animation.Infinite
        running: root.metadataMarqueeActive

        NumberAnimation {
            target: metadataMarquee
            property: "currentX"
            from: root.metadataScrollFrom
            to: root.metadataScrollTo
            duration: Math.max(2500, root.metadataOverflow * 35)
            easing.type: Easing.Linear
        }

        PauseAnimation { duration: 700 }

        NumberAnimation {
            target: metadataMarquee
            property: "currentX"
            from: root.metadataScrollTo
            to: root.metadataScrollFrom
            duration: Math.max(2500, root.metadataOverflow * 35)
            easing.type: Easing.Linear
        }

        PauseAnimation { duration: 700 }
    }

    SequentialAnimation {
        id: lyricTransition

        ParallelAnimation {
            NumberAnimation {
                target: lyricColumn
                property: "opacity"
                to: Plasmoid.configuration.lyricAnimationStyle === "fade" ? 0 : 1
                duration: Plasmoid.configuration.lyricAnimationStyle === "fade"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 0.75) : 0
                easing.type: Easing.OutQuad
            }

            NumberAnimation {
                target: lyricColumn
                property: "y"
                to: Plasmoid.configuration.lyricAnimationStyle === "slideUp" ? 12
                    : Plasmoid.configuration.lyricAnimationStyle === "slideDown" ? -12 : 0
                duration: Plasmoid.configuration.lyricAnimationStyle === "slideUp"
                          || Plasmoid.configuration.lyricAnimationStyle === "slideDown"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 0.75) : 0
                easing.type: Easing.OutQuad
            }

            NumberAnimation {
                target: lyricColumn
                property: "scale"
                to: Plasmoid.configuration.lyricAnimationStyle === "scale" ? 0.85 : 1
                duration: Plasmoid.configuration.lyricAnimationStyle === "scale"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 0.75) : 0
                easing.type: Easing.OutQuad
            }
        }

        ScriptAction {
            script: {
                previousLyricLabel.text = root.pendingPreviousText
                lyricLabel.text = root.pendingDisplayText
                nextLyricLabel.text = root.pendingNextText
                metadataMarquee.stop()
                metadataMarquee.currentX = root.metadataScrollFrom
                if (root.metadataMarqueeActive)
                    metadataMarquee.start()
            }
        }

        ParallelAnimation {
            NumberAnimation {
                target: lyricColumn
                property: "opacity"
                to: 1
                duration: Plasmoid.configuration.lyricAnimationStyle === "fade"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 1.1) : 0
                easing.type: Easing.InQuad
            }

            NumberAnimation {
                target: lyricColumn
                property: "y"
                to: 0
                duration: Plasmoid.configuration.lyricAnimationStyle === "slideUp"
                          || Plasmoid.configuration.lyricAnimationStyle === "slideDown"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 1.1) : 0
                easing.type: Easing.OutQuad
            }

            NumberAnimation {
                target: lyricColumn
                property: "scale"
                to: 1
                duration: Plasmoid.configuration.lyricAnimationStyle === "scale"
                          ? Math.round(Plasmoid.configuration.lyricTransitionDuration * 1.1) : 0
                easing.type: Easing.OutBack
            }
        }
    }

    Timer {
        interval: 200
        running: true
        repeat: true

        onTriggered: {
            var xhr = new XMLHttpRequest()

            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200) {
                        try {
                            root.updateDisplay(JSON.parse(xhr.responseText))
                        } catch (error) {
                            lyricLabel.text = ""
                        }
                    } else {
                        lyricLabel.text = ""
                    }
                }
            }

            xhr.open(
                "GET",
                "http://127.0.0.1:5000/lyrics?cache_enabled="
                    + Plasmoid.configuration.cacheEnabled
                    + "&offset_ms="
                    + Plasmoid.configuration.lyricOffsetMs
                   + "&retry_interval="
                   + Plasmoid.configuration.lyricsRetryIntervalSeconds
                   + "&lyrics_provider="
                   + encodeURIComponent(Plasmoid.configuration.lyricsProvider),
                true
            )
            xhr.send()
        }
    }
}
