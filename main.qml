import QtQuick
import "qml"

Window {
    id: root

    width: 800
    height: 600
    // minimumWidth: 800
    // minimumHeight: 600
    // maximumWidth: 800
    // maximumHeight: 600

    visible: true
    title: qsTr("PageViewer")

    Item {
        anchors.fill:parent

        Panel {
            anchors.fill: parent
        }
    }
}
