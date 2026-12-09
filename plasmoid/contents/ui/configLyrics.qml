import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth

    property alias cfg_showLyrics: showLyrics.checked
    property alias cfg_showTitle: showTitle.checked
    property alias cfg_showArtist: showArtist.checked
    property alias cfg_showAlbum: showAlbum.checked
    property alias cfg_lyricFontSize: fontSizeSlider.value
    property alias cfg_lyricTextColor: lyricColorField.text
    property alias cfg_lyricTransitionDuration: transitionDurationSlider.value
    property alias cfg_lyricDisplayMode: displayModeCombo.currentValue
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
    }
}
