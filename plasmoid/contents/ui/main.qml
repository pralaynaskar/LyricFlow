
import QtQuick 2.15
import QtQuick.Layouts 1.3
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore

PlasmoidItem {
    id: root
    Layout.minimumWidth: 100
    Layout.preferredWidth: 300
    Layout.maximumWidth: 500
    Layout.minimumHeight: 32
    Layout.preferredHeight: 40
    Layout.maximumHeight: 60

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
        id: lyricTimer
        interval: 200
        running: true
        repeat: true

        onTriggered: {
            var xhr = new XMLHttpRequest()
            xhr.onreadystatechange = function() {
                if (xhr.status === 200) {
                    if (xhr.responseText !== lyricLabel.text) {
                        lyricLabel.text = xhr.responseText || ""
                    }
                } else {
                    lyricLabel.text = ""
                }
            }
            xhr.open("GET", "http://127.0.0.1:5000/", true)
            xhr.send()
        }
    }
}
