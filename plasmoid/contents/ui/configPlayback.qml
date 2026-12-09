import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth
    property string cacheStatus: ""
    property string backendStatus: "Checking..."
    property bool backendWasConnected: false
    property bool backendRequestInFlight: false

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            if (page.backendRequestInFlight)
                return

            if (page.backendStatus !== "Checking..." && page.backendStatus !== "Connected")
                page.backendStatus = "Reconnecting..."

            page.backendRequestInFlight = true
            var xhr = new XMLHttpRequest()
            var completed = false

            function finish(success) {
                if (completed)
                    return
                completed = true
                page.backendRequestInFlight = false

                if (success) {
                    page.backendWasConnected = true
                    page.backendStatus = "Connected"
                } else {
                    page.backendStatus = page.backendWasConnected
                        ? "Reconnecting..." : "Disconnected"
                }
            }

            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE)
                    finish(xhr.status === 200)
            }
            xhr.onerror = function() { finish(false) }
            xhr.open("GET", "http://127.0.0.1:5000/lyrics", true)
            xhr.send()
        }
    }

    property alias cfg_cacheEnabled: cacheEnabled.checked
    property alias cfg_diagnosticMode: diagnosticModeSwitch.checked
    property string diagnosticStatus: "Diagnostic mode is off"
    property alias cfg_lyricsProvider: lyricsProviderCombo.currentValue
    property alias cfg_hideWhenNoMusic: hideWhenNoMusic.checked
    property alias cfg_lyricsRetryIntervalSeconds: retryIntervalSlider.value
    property alias cfg_lyricOffsetMs: offsetSlider.value

    Kirigami.FormLayout {
        width: page.availableWidth

    QQC2.Label {
        Kirigami.FormData.label: "Backend"
        text: "● " + page.backendStatus
        color: page.backendStatus === "Connected" ? "#16a34a"
             : page.backendStatus === "Disconnected" ? "#dc2626" : "#d97706"
    }

    QQC2.Switch {
        id: diagnosticModeSwitch
        Kirigami.FormData.label: "Diagnostics"
        text: "Enable diagnostic logging"

        onClicked: {
            page.diagnosticStatus = "Updating diagnostic mode..."

            var xhr = new XMLHttpRequest()
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200) {
                        page.diagnosticStatus = checked
                            ? "Diagnostic logging enabled."
                            : "Diagnostic logging disabled."
                    } else {
                        page.diagnosticStatus = "Unable to update diagnostic mode. Check backend."
                    }
                }
            }
            xhr.onerror = function() {
                page.diagnosticStatus = "Backend is disconnected. Diagnostic setting will apply when the backend is available."
            }

            xhr.open("POST", "http://127.0.0.1:5000/diagnostics/toggle", true)
            xhr.setRequestHeader("Content-Type", "application/json")
            xhr.send(JSON.stringify({"enabled": checked}))
        }
    }

    QQC2.Label {
        text: page.diagnosticStatus
        wrapMode: Text.WordWrap
    }

    QQC2.Slider {
        id: offsetSlider
        Kirigami.FormData.label: "Synchronization"
        from: -5000
        to: 5000
        stepSize: 100
        value: 0
    }

    QQC2.Label {
        text: offsetSlider.value === 0
            ? "Timing offset: 0 ms (Normal)"
            : "Timing offset: " + offsetSlider.value + " ms"
    }

    QQC2.Switch {
        id: hideWhenNoMusic
        Kirigami.FormData.label: "Playback"
        text: "Hide widget when no music is playing"
    }

    QQC2.Slider {
        id: retryIntervalSlider
        Kirigami.FormData.label: "Automatic Retry"
        from: 10
        to: 300
        stepSize: 10
        value: 30
    }

    QQC2.Label {
        text: "Retry interval: " + retryIntervalSlider.value + " seconds"
        wrapMode: Text.WordWrap
    }

        QQC2.ComboBox {
        id: lyricsProviderCombo
        Kirigami.FormData.label: "Lyrics search provider"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "LRCLIB", value: "LRCLib" }
        ]
        currentIndex: 0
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
}
