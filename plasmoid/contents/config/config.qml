import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Lyrics"
        icon: "format-text"
        source: "configLyrics.qml"
    }
    ConfigCategory {
        name: "Appearance"
        icon: "preferences-desktop-theme"
        source: "configAppearance.qml"
    }
    ConfigCategory {
        name: "Layout"
        icon: "transform-move"
        source: "configLayout.qml"
    }
    ConfigCategory {
        name: "Playback & Storage"
        icon: "media-playback-start"
        source: "configPlayback.qml"
    }
    ConfigCategory {
        name: "Import / Export"
        icon: "document-save"
        source: "configImportExport.qml"
    }
}
