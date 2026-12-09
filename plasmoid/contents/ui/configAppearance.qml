import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth

    property alias cfg_showSongProgress: showSongProgress.checked
    property alias cfg_showWidgetBackground: showWidgetBackground.checked
    property alias cfg_widgetBackgroundColor: widgetBackgroundColorField.text
    property alias cfg_widgetBackgroundOpacity: widgetBackgroundOpacitySlider.value
    property alias cfg_widgetBackgroundRadius: widgetBackgroundRadiusSlider.value
    property alias cfg_progressBarColor: progressBarColorField.text
    property alias cfg_widgetOpacity: opacitySlider.value

    property alias cfg_lyricLetterSpacing: lyricLetterSpacingSlider.value
    property alias cfg_lyricFontWeight: lyricFontWeightCombo.currentValue
    property alias cfg_lyricTextDecoration: lyricTextDecorationCombo.currentValue
    property alias cfg_lyricFontItalic: lyricFontItalicSwitch.checked
    property alias cfg_lyricFontFamily: lyricFontFamilyField.text
    property alias cfg_lyricAnimationStyle: lyricAnimationStyleCombo.currentValue
    property alias cfg_activeLyricHighlightEnabled: activeLyricHighlightEnabled.checked
    property alias cfg_activeLyricHighlightColor: activeLyricHighlightColorField.text
    property alias cfg_activeLyricHighlightOpacity: activeLyricHighlightOpacitySlider.value
    property alias cfg_activeLyricHighlightRadius: activeLyricHighlightRadiusSlider.value
    property alias cfg_lyricShadowEnabled: lyricShadowEnabled.checked
    property alias cfg_lyricShadowColor: lyricShadowColorField.text
    property alias cfg_lyricShadowBlur: lyricShadowBlurSlider.value
    property alias cfg_lyricShadowX: lyricShadowXSlider.value
    property alias cfg_lyricShadowY: lyricShadowYSlider.value
    property alias cfg_lyricGlowEnabled: lyricGlowEnabled.checked
    property alias cfg_lyricGlowColor: lyricGlowColorField.text
    property alias cfg_lyricGlowIntensity: lyricGlowIntensitySlider.value
    Kirigami.FormLayout {
        width: page.availableWidth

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

     QQC2.Switch {
         id: lyricShadowEnabled
         Kirigami.FormData.label: "Lyrics shadow"
         text: "Enable text shadow"
     }

     QQC2.TextField {
         id: lyricShadowColorField
         Kirigami.FormData.label: "Shadow color"
         placeholderText: "#000000"
     }

     QQC2.Slider {
         id: lyricShadowBlurSlider
         Kirigami.FormData.label: "Shadow blur"
         from: 0
         to: 20
         stepSize: 1
         value: 4
     }

     QQC2.Slider {
         id: lyricShadowXSlider
         Kirigami.FormData.label: "Shadow X offset"
         from: -10
         to: 10
         stepSize: 1
         value: 1
     }

     QQC2.Slider {
         id: lyricShadowYSlider
         Kirigami.FormData.label: "Shadow Y offset"
         from: -10
         to: 10
         stepSize: 1
         value: 1
     }

     QQC2.Switch {
         id: lyricGlowEnabled
         Kirigami.FormData.label: "Lyrics glow"
         text: "Enable glow effect"
     }

     QQC2.TextField {
         id: lyricGlowColorField
         Kirigami.FormData.label: "Glow color"
         placeholderText: "#3b82f6"
     }

     QQC2.Slider {
         id: lyricGlowIntensitySlider
         Kirigami.FormData.label: "Glow intensity"
         from: 0
         to: 20
         stepSize: 1
         value: 5
     }

     QQC2.Switch {
         id: activeLyricHighlightEnabled
         Kirigami.FormData.label: "Active lyric highlight"
         text: "Enable background highlight"
     }

     QQC2.TextField {
         id: activeLyricHighlightColorField
         Kirigami.FormData.label: "Highlight color"
         placeholderText: "#3b82f6"
     }

     QQC2.Slider {
         id: activeLyricHighlightOpacitySlider
         Kirigami.FormData.label: "Highlight opacity"
         from: 0
         to: 100
         stepSize: 5
         value: 20
     }

     QQC2.Slider {
         id: activeLyricHighlightRadiusSlider
         Kirigami.FormData.label: "Highlight corner radius"
         from: 0
         to: 30
         stepSize: 1
         value: 8
     }

    QQC2.ComboBox {
        id: lyricFontWeightCombo
        Kirigami.FormData.label: "Lyrics font weight"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Light", value: 300 },
            { text: "Normal", value: 400 },
            { text: "Medium", value: 500 },
            { text: "DemiBold", value: 600 },
            { text: "Bold", value: 700 }
        ]
    }

    QQC2.ComboBox {
        id: lyricTextDecorationCombo
        Kirigami.FormData.label: "Lyrics text decoration"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "None", value: "none" },
            { text: "Underline", value: "underline" },
            { text: "Overline", value: "overline" },
            { text: "Strikethrough", value: "strikethrough" }
        ]
    }

    QQC2.Switch {
        id: lyricFontItalicSwitch
        Kirigami.FormData.label: "Lyrics font style"
        text: "Italic"
    }

    QQC2.TextField {
        id: lyricFontFamilyField
        Kirigami.FormData.label: "Lyrics font family"
        placeholderText: "Inter"
    }

    QQC2.Slider {
        id: lyricLetterSpacingSlider
        Kirigami.FormData.label: "Lyrics letter spacing"
        from: -2
        to: 10
        stepSize: 1
        value: 0
    }

     QQC2.ComboBox {
         id: lyricAnimationStyleCombo
         Kirigami.FormData.label: "Lyrics animation"
         textRole: "text"
         valueRole: "value"
         model: [
             { text: "Fade", value: "fade" },
             { text: "Slide up", value: "slideUp" },
             { text: "Slide down", value: "slideDown" },
             { text: "Scale", value: "scale" },
             { text: "None", value: "none" }
         ]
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
    }
}
