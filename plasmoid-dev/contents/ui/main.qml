import QtQuick 2.15
import QtQuick.Layouts 1.3
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.plasmoid 2.0

PlasmoidItem {
    id: root
    opacity: Plasmoid.configuration.widgetOpacity / 100
    property string pendingDisplayText: ""
    property string pendingPreviousText: ""
    property string pendingNextText: ""
    property real songProgress: 0
    property bool metadataFallback: false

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

    function refreshLyrics() {
        var xhr = new XMLHttpRequest()
        xhr.open("POST", "http://127.0.0.1:5000/lyrics/refresh", true)
        xhr.send()
    }

    function updateDisplay(data) {
        var track = data.track || {}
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
        var current = Plasmoid.configuration.showLyrics
                    ? (data.current_lyric || "") : ""

        if (Plasmoid.configuration.showLyrics && !current) {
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

        if (Plasmoid.configuration.showLyrics && index >= 0) {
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
        id: songProgressTrack
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 3
        radius: 2
        color: "#606060"
        opacity: 0.25
        visible: Plasmoid.configuration.showSongProgress
        z: 0

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * root.songProgress
            radius: 2
            color: Plasmoid.configuration.progressBarColor || "#3b82f6"
            opacity: 0.75
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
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
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pointSize: Plasmoid.configuration.lyricFontSize
                color: Plasmoid.configuration.lyricTextColor
                opacity: 0.55
            }

            Item {
                id: lyricViewport
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Text {
                    id: lyricLabel
                    text: ""
                    height: parent.height
                    width: root.metadataMarqueeActive
                        ? implicitWidth : parent.width
                    x: root.metadataMarqueeActive ? metadataMarquee.currentX : 0
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.metadataMarqueeActive
                        ? Text.AlignLeft : Text.AlignHCenter
                    wrapMode: Text.NoWrap
                    elide: Text.ElideNone
                    font.pointSize: Plasmoid.configuration.lyricFontSize
                    font.weight: Font.DemiBold
                    color: Plasmoid.configuration.lyricTextColor
                }
            }

            PlasmaComponents.Label {
                id: nextLyricLabel
                text: ""
                visible: root.effectiveLineCount >= 3
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pointSize: Plasmoid.configuration.lyricFontSize
                color: Plasmoid.configuration.lyricTextColor
                opacity: 0.55
            }
        }

        PlasmaComponents.ToolButton {
            id: refreshButton
            icon.name: "view-refresh"
            visible: widgetHover.hovered
            opacity: visible ? 1 : 0

            onClicked: root.refreshLyrics()

            Layout.alignment: Qt.AlignVCenter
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

        NumberAnimation {
            target: lyricColumn
            property: "opacity"
            to: 0
            duration: Math.round(Plasmoid.configuration.lyricTransitionDuration * 0.75)
            easing.type: Easing.OutQuad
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

        NumberAnimation {
            target: lyricColumn
            property: "opacity"
            to: 1
            duration: Math.round(Plasmoid.configuration.lyricTransitionDuration * 1.1)
            easing.type: Easing.InQuad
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
                    + Plasmoid.configuration.lyricOffsetMs,
                true
            )
            xhr.send()
        }
    }
}
