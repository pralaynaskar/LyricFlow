import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.4 as Kirigami

QQC2.ScrollView {
    id: page
    clip: true
    contentWidth: availableWidth

    property alias cfg_widgetPadding: widgetPaddingSlider.value
    property alias cfg_verticalPadding: verticalPaddingSlider.value
    property alias cfg_widgetPosition: widgetPositionCombo.currentValue
    property alias cfg_metadataScrollDirection: metadataDirectionCombo.currentValue
    property alias cfg_widgetWidthMode: widgetWidthCombo.currentValue

    Kirigami.FormLayout {
        width: page.availableWidth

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
    }
}
