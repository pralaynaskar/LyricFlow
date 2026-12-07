import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

Kirigami.FormLayout {
    id: page
    property string cacheStatus: ""

    property alias cfg_showLyrics: showLyrics.checked
    property alias cfg_showTitle: showTitle.checked
    property alias cfg_showArtist: showArtist.checked
    property alias cfg_showAlbum: showAlbum.checked
    property alias cfg_cacheEnabled: cacheEnabled.checked

    QQC2.Switch {
        id: showLyrics
        Kirigami.FormData.label: "Display"
        text: "Show lyrics"
    }

    QQC2.Switch {
        id: showTitle
        text: "Show song title"
    }

    QQC2.Switch {
        id: showArtist
        text: "Show artist name"
    }

    QQC2.Switch {
        id: showAlbum
        text: "Show album name"
    }

    QQC2.Switch {
        id: cacheEnabled
        Kirigami.FormData.label: "Storage"
        text: "Enable lyric cache"
    }

    QQC2.Button {
    text: "Clear lyric cache"

    onClicked: {
        page.cacheStatus = "Clearing cache..."

        var xhr = new XMLHttpRequest()

        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    page.cacheStatus = "Lyric cache cleared successfully."
                } else {
                    page.cacheStatus = "Unable to clear cache. Backend may be stopped."
                }
            }
        }

        xhr.onerror = function() {
            page.cacheStatus = "Backend is stopped. Start music or clear cache using the terminal."
        }

        xhr.open("POST", "http://127.0.0.1:5000/cache/clear", true)
        xhr.send()
    }
}

    QQC2.Label {
        text: page.cacheStatus
        wrapMode: Text.WordWrap
    }
}
