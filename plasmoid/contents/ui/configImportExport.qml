import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.3
import QtQuick.Dialogs

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth

    property alias cfg_showLyrics: settingsStore.showLyrics
    property alias cfg_showTitle: settingsStore.showTitle
    property alias cfg_showArtist: settingsStore.showArtist
    property alias cfg_showAlbum: settingsStore.showAlbum
    property alias cfg_showSongProgress: settingsStore.showSongProgress
    property alias cfg_showWidgetBackground: settingsStore.showWidgetBackground
    property alias cfg_widgetBackgroundColor: settingsStore.widgetBackgroundColor
    property alias cfg_widgetBackgroundOpacity: settingsStore.widgetBackgroundOpacity
    property alias cfg_widgetBackgroundRadius: settingsStore.widgetBackgroundRadius
    property alias cfg_progressBarColor: settingsStore.progressBarColor
    property alias cfg_metadataScrollDirection: settingsStore.metadataScrollDirection
    property alias cfg_lyricAlignment: settingsStore.lyricAlignment
    property alias cfg_previousLyricOpacity: settingsStore.previousLyricOpacity
    property alias cfg_nextLyricOpacity: settingsStore.nextLyricOpacity
    property alias cfg_widgetWidthMode: settingsStore.widgetWidthMode
    property alias cfg_lyricFontWeight: settingsStore.lyricFontWeight
    property alias cfg_lyricTextDecoration: settingsStore.lyricTextDecoration
    property alias cfg_lyricFontItalic: settingsStore.lyricFontItalic
    property alias cfg_lyricFontFamily: settingsStore.lyricFontFamily
    property alias cfg_lyricFontSize: settingsStore.lyricFontSize
    property alias cfg_lyricLetterSpacing: settingsStore.lyricLetterSpacing
    property alias cfg_lyricTextColor: settingsStore.lyricTextColor
    property alias cfg_lyricShadowEnabled: settingsStore.lyricShadowEnabled
    property alias cfg_lyricShadowColor: settingsStore.lyricShadowColor
    property alias cfg_lyricShadowBlur: settingsStore.lyricShadowBlur
    property alias cfg_lyricShadowX: settingsStore.lyricShadowX
    property alias cfg_lyricShadowY: settingsStore.lyricShadowY
    property alias cfg_lyricGlowEnabled: settingsStore.lyricGlowEnabled
    property alias cfg_lyricGlowColor: settingsStore.lyricGlowColor
    property alias cfg_lyricGlowIntensity: settingsStore.lyricGlowIntensity
    property alias cfg_activeLyricHighlightEnabled: settingsStore.activeLyricHighlightEnabled
    property alias cfg_activeLyricHighlightColor: settingsStore.activeLyricHighlightColor
    property alias cfg_activeLyricHighlightOpacity: settingsStore.activeLyricHighlightOpacity
    property alias cfg_activeLyricHighlightRadius: settingsStore.activeLyricHighlightRadius
    property alias cfg_widgetPadding: settingsStore.widgetPadding
    property alias cfg_verticalPadding: settingsStore.verticalPadding
    property alias cfg_widgetPosition: settingsStore.widgetPosition
    property alias cfg_widgetOpacity: settingsStore.widgetOpacity
    property alias cfg_lyricOffsetMs: settingsStore.lyricOffsetMs
    property alias cfg_lyricDisplayMode: settingsStore.lyricDisplayMode
    property alias cfg_lyricAnimationStyle: settingsStore.lyricAnimationStyle
    property alias cfg_lyricTransitionDuration: settingsStore.lyricTransitionDuration
    property alias cfg_hideWhenNoMusic: settingsStore.hideWhenNoMusic
    property alias cfg_cacheEnabled: settingsStore.cacheEnabled
    property alias cfg_lyricsRetryIntervalSeconds: settingsStore.lyricsRetryIntervalSeconds

    readonly property var settingNames: ["showLyrics", "showTitle", "showArtist", "showAlbum", "showSongProgress", "showWidgetBackground", "widgetBackgroundColor", "widgetBackgroundOpacity", "widgetBackgroundRadius", "progressBarColor", "metadataScrollDirection", "lyricAlignment", "previousLyricOpacity", "nextLyricOpacity", "widgetWidthMode", "lyricFontWeight", "lyricTextDecoration", "lyricFontItalic", "lyricFontFamily", "lyricFontSize", "lyricLetterSpacing", "lyricTextColor", "lyricShadowEnabled", "lyricShadowColor", "lyricShadowBlur", "lyricShadowX", "lyricShadowY", "lyricGlowEnabled", "lyricGlowColor", "lyricGlowIntensity", "activeLyricHighlightEnabled", "activeLyricHighlightColor", "activeLyricHighlightOpacity", "activeLyricHighlightRadius", "widgetPadding", "verticalPadding", "widgetPosition", "widgetOpacity", "lyricOffsetMs", "lyricDisplayMode", "lyricAnimationStyle", "lyricTransitionDuration", "hideWhenNoMusic", "cacheEnabled", "lyricsRetryIntervalSeconds"]

    QtObject {
        id: settingsStore
        property bool showLyrics: true
        property bool showTitle: false
        property bool showArtist: false
        property bool showAlbum: false
        property bool showSongProgress: false
        property bool showWidgetBackground: false
        property string widgetBackgroundColor: "#1e1e2e"
        property int widgetBackgroundOpacity: 75
        property int widgetBackgroundRadius: 10
        property string progressBarColor: "#3b82f6"
        property string metadataScrollDirection: "right-to-left"
        property string lyricAlignment: "center"
        property int previousLyricOpacity: 55
        property int nextLyricOpacity: 55
        property string widgetWidthMode: "default"
        property int lyricFontWeight: 600
        property string lyricTextDecoration: "none"
        property bool lyricFontItalic: false
        property string lyricFontFamily: "Inter"
        property int lyricFontSize: 11
        property int lyricLetterSpacing: 0
        property string lyricTextColor: "#ffffff"
        property bool lyricShadowEnabled: false
        property string lyricShadowColor: "#000000"
        property int lyricShadowBlur: 4
        property int lyricShadowX: 1
        property int lyricShadowY: 1
        property bool lyricGlowEnabled: false
        property string lyricGlowColor: "#3b82f6"
        property int lyricGlowIntensity: 5
        property bool activeLyricHighlightEnabled: false
        property string activeLyricHighlightColor: "#3b82f6"
        property int activeLyricHighlightOpacity: 20
        property int activeLyricHighlightRadius: 8
        property int widgetPadding: 12
        property int verticalPadding: 0
        property string widgetPosition: "center"
        property int widgetOpacity: 100
        property int lyricOffsetMs: 0
        property string lyricDisplayMode: "single"
        property string lyricAnimationStyle: "fade"
        property int lyricTransitionDuration: 200
        property bool hideWhenNoMusic: false
        property bool cacheEnabled: true
        property int lyricsRetryIntervalSeconds: 30
    }

    function settingsObject() {
        var result = {}
        for (var i = 0; i < settingNames.length; ++i) {
            var key = settingNames[i]
            result[key] = page["cfg_" + key]
        }
        return result
    }

    function sendRequest(url, payload, callback) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                var result = null
                try {
                    result = JSON.parse(xhr.responseText)
                } catch (e) {}
                callback(xhr.status === 200, result)
            }
        }
        xhr.onerror = function() {
            callback(false, null)
        }
        xhr.open("POST", url, true)
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.send(JSON.stringify(payload))
    }

    function localPath(url) {
        return decodeURIComponent(url.toString().replace(/^file:\/\//, ""))
    }

    function exportSettings(url) {
        page.statusText = "Exporting settings..."
        sendRequest(
            "http://127.0.0.1:5000/settings/export",
            { path: localPath(url), settings: settingsObject() },
            function(ok, result) {
                page.statusText = ok
                    ? "Settings exported successfully."
                    : "Export failed: " + (result ? result.error : "Backend unavailable")
            }
        )
    }

    function importSettings(url) {
        page.statusText = "Importing settings..."
        sendRequest(
            "http://127.0.0.1:5000/settings/import",
            { path: localPath(url) },
            function(ok, result) {
                if (!ok || !result || !result.settings) {
                    page.statusText = "Import failed: " +
                        (result ? result.error : "Backend unavailable")
                    return
                }

                var imported = 0
                var values = result.settings

                for (var i = 0; i < settingNames.length; ++i) {
                    var key = settingNames[i]
                    if (Object.prototype.hasOwnProperty.call(values, key) &&
                            typeof values[key] === typeof page["cfg_" + key]) {
                        page["cfg_" + key] = values[key]
                        imported++
                    }
                }

                page.statusText = "Imported " + imported + " settings successfully."
            }
        )
    }

    property string statusText: ""

    ColumnLayout {
        width: page.availableWidth
        spacing: 12

        QQC2.Label {
            text: "Settings Backup"
            font.bold: true
            font.pixelSize: 16
        }

        QQC2.Label {
            text: "Export your LyricFlow configuration to a JSON file or restore it later."
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        QQC2.Button {
            text: "Export Settings"
            icon.name: "document-export"
            Layout.fillWidth: true
            onClicked: exportDialog.open()
        }

        QQC2.Button {
            text: "Import Settings"
            icon.name: "document-import"
            Layout.fillWidth: true
            onClicked: importDialog.open()
        }

        QQC2.Label {
            text: page.statusText
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        QQC2.Label {
            text: "Importing a backup updates the available LyricFlow settings."
            opacity: 0.7
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }

    FileDialog {
        id: exportDialog
        title: "Export LyricFlow Settings"
        fileMode: FileDialog.SaveFile
        nameFilters: ["JSON files (*.json)"]
        onAccepted: page.exportSettings(selectedFile)
    }

    FileDialog {
        id: importDialog
        title: "Import LyricFlow Settings"
        fileMode: FileDialog.OpenFile
        nameFilters: ["JSON files (*.json)"]
        onAccepted: page.importSettings(selectedFile)
    }
}
