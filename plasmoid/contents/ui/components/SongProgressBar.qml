import QtQuick
import org.kde.plasma.plasmoid 2.0

Rectangle {
    id: progressTrack

    property real progress: 0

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

        width: parent.width * progressTrack.progress
        radius: 2

        color: Plasmoid.configuration.progressBarColor || "#3b82f6"
        opacity: 0.75
    }
}
