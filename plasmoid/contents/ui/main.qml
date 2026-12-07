import QtQuick 2.15
import QtQuick.Layouts 1.3
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.plasmoid 2.0

PlasmoidItem {
    id: root

    Layout.minimumWidth: 100
    Layout.preferredWidth: 300
    Layout.maximumWidth: 500
    Layout.minimumHeight: 32
    Layout.preferredHeight: 40
    Layout.maximumHeight: 60

    function updateDisplay(data) {
        var parts = []
        var track = data.track || {}

        if (Plasmoid.configuration.showTitle && track.title) {
            parts.push(track.title)
        }

        if (Plasmoid.configuration.showArtist && track.artist) {
            parts.push(track.artist)
        }

        if (Plasmoid.configuration.showAlbum && track.album) {
            parts.push(track.album)
        }

        if (Plasmoid.configuration.showLyrics && data.current_lyric) {
            parts.push(data.current_lyric)
        }


        lyricLabel.text = parts.join("  •  ")
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 0

        Item {
            Layout.fillWidth: true
        }

        PlasmaComponents.Label {
            id: lyricLabel
            text: ""
            color: "white"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
            font.pointSize: 11
            font.weight: Font.DemiBold
            Layout.maximumWidth: 500
            Layout.maximumHeight: 48
        }

        Item {
            Layout.fillWidth: true
            Layout.maximumWidth: 500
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
                    + Plasmoid.configuration.cacheEnabled,
                true
            )
            xhr.send()
        }
    }
}
