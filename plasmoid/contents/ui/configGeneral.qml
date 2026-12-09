import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth
    property string cacheStatus: ""

    property alias cfg_showLyrics: showLyrics.checked
    property alias cfg_showTitle: showTitle.checked
    property alias cfg_showArtist: showArtist.checked
    property alias cfg_showAlbum: showAlbum.checked
    property alias cfg_showSongProgress: showSongProgress.checked
    property alias cfg_showWidgetBackground: showWidgetBackground.checked
    property alias cfg_widgetBackgroundColor: widgetBackgroundColorField.text
    property alias cfg_widgetBackgroundOpacity: widgetBackgroundOpacitySlider.value
    property alias cfg_widgetBackgroundRadius: widgetBackgroundRadiusSlider.value
    property alias cfg_progressBarColor: progressBarColorField.text
    property alias cfg_cacheEnabled: cacheEnabled.checked
    property alias cfg_lyricsProvider: lyricsProviderCombo.currentValue
    property alias cfg_lyricFontSize: fontSizeSlider.value
    property alias cfg_lyricTextColor: lyricColorField.text
    property alias cfg_widgetOpacity: opacitySlider.value
    property alias cfg_widgetPadding: widgetPaddingSlider.value
    property alias cfg_verticalPadding: verticalPaddingSlider.value
    property alias cfg_widgetPosition: widgetPositionCombo.currentValue
    property alias cfg_lyricOffsetMs: offsetSlider.value
    property alias cfg_lyricTransitionDuration: transitionDurationSlider.value
    property alias cfg_lyricDisplayMode: displayModeCombo.currentValue
    property alias cfg_metadataScrollDirection: metadataDirectionCombo.currentValue
    property alias cfg_widgetWidthMode: widgetWidthCombo.currentValue
    property alias cfg_lyricAlignment: alignmentCombo.currentValue
    property alias cfg_previousLyricOpacity: previousOpacitySlider.value
    property alias cfg_nextLyricOpacity: nextOpacitySlider.value

    Kirigami.FormLayout {
        width: page.availableWidth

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
        id: showSongProgress
        Kirigami.FormData.label: "Appearance"
        text: "Show song progress bar"
    }

    QQC2.Switch {
        id: showWidgetBackground
        Kirigami.FormData.label: "Widget background"
        text: "Enable background"
    }

    QQC2.TextField {
        id: widgetBackgroundColorField
        Kirigami.FormData.label: "Background color"
        placeholderText: "#1e1e2e"
    }

    QQC2.Slider {
        id: widgetBackgroundOpacitySlider
        Kirigami.FormData.label: "Background opacity"
        from: 0
        to: 100
        stepSize: 5
        value: 75
    }

    QQC2.Label {
        text: "Background opacity: " + widgetBackgroundOpacitySlider.value + "%"
    }

    QQC2.Slider {
        id: widgetBackgroundRadiusSlider
        Kirigami.FormData.label: "Corner radius"
        from: 0
        to: 30
        stepSize: 1
        value: 10
    }

    QQC2.Label {
        text: "Corner radius: " + widgetBackgroundRadiusSlider.value + " px"
    }

    QQC2.TextField {
        id: progressBarColorField
        Kirigami.FormData.label: "Progress bar color"
        placeholderText: "#3b82f6"
    }

    QQC2.Slider {
        id: fontSizeSlider
        Kirigami.FormData.label: "Appearance"
        from: 8
        to: 24
        stepSize: 1
        value: 11
    }

    QQC2.Label {
        text: "Lyric font size: " + fontSizeSlider.value
    }

    QQC2.TextField {
        id: lyricColorField
        Kirigami.FormData.label: "Lyric text color"
        placeholderText: "#ffffff"
    }

    QQC2.Slider {
        id: opacitySlider
        Kirigami.FormData.label: "Widget opacity"
        from: 20
        to: 100
        stepSize: 5
        value: 100
    }

    QQC2.Label {
        text: "Opacity: " + opacitySlider.value + "%"
    }

    QQC2.Slider {
        id: widgetPaddingSlider
        Kirigami.FormData.label: "Horizontal padding"
        from: 0
        to: 40
        stepSize: 1
        value: 12
    }

    QQC2.Label {
        text: "Horizontal padding: " + widgetPaddingSlider.value + " px"
    }

    QQC2.Slider {
        id: verticalPaddingSlider
        Kirigami.FormData.label: "Vertical padding"
        from: 0
        to: 20
        stepSize: 1
        value: 0
    }

    QQC2.Label {
        text: "Vertical padding: " + verticalPaddingSlider.value + " px"
    }

    QQC2.ComboBox {
        id: widgetPositionCombo
        Kirigami.FormData.label: "Widget content position"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Top", value: "top" },
            { text: "Center", value: "center" },
            { text: "Bottom", value: "bottom" }
        ]
        currentIndex: 1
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

    QQC2.ComboBox {
        id: displayModeCombo
        Kirigami.FormData.label: "Lyric display mode"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Single Line", value: "single" },
            { text: "Two Lines", value: "two" },
            { text: "Three Lines", value: "three" }
        ]
        currentIndex: 0
    }

    QQC2.ComboBox {
        id: metadataDirectionCombo
        Kirigami.FormData.label: "Metadata scroll direction"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Right to Left", value: "right-to-left" },
            { text: "Left to Right", value: "left-to-right" }
        ]
        currentIndex: 0
    }

    QQC2.ComboBox {
        id: alignmentCombo
        Kirigami.FormData.label: "Lyrics alignment"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Left", value: "left" },
            { text: "Center", value: "center" },
            { text: "Right", value: "right" }
        ]
        currentIndex: 1
    }

    QQC2.Slider {
        id: previousOpacitySlider
        Kirigami.FormData.label: "Previous lyric opacity"
        from: 0
        to: 100
        stepSize: 5
        value: 55
    }

    QQC2.Label {
        text: "Previous line: " + previousOpacitySlider.value + "%"
    }

    QQC2.Slider {
        id: nextOpacitySlider
        Kirigami.FormData.label: "Next lyric opacity"
        from: 0
        to: 100
        stepSize: 5
        value: 55
    }

    QQC2.Label {
        text: "Next line: " + nextOpacitySlider.value + "%"
    }

    QQC2.ComboBox {
        id: widgetWidthCombo
        Kirigami.FormData.label: "Widget width"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Compact (200 px)", value: "compact" },
            { text: "Default (400 px)", value: "default" },
            { text: "Wide (400 px)", value: "wide" },
            { text: "Extra Wide (500 px)", value: "extra-wide" },
            { text: "Auto (based on text)", value: "auto" }
        ]
        currentIndex: 1
    }

    QQC2.Slider {
        id: transitionDurationSlider
        Kirigami.FormData.label: "Lyrics animation"
        from: 100
        to: 1000
        stepSize: 50
        value: 200
    }

    QQC2.Label {
        text: "Transition duration: " + transitionDurationSlider.value + " ms"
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
