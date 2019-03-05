import QtQuick 2.3

Item {
    id: image

    property string pageNumber: ""
    property string source: ""
    property int fillMode: Image.PreserveAspectCrop
    property bool atLeft: false

    Image {
        anchors.fill: parent
        source: image.source
        fillMode: image.fillMode
        mipmap: true
    }

    PageNumText {
        id: pageNum
        anchors.right: atLeft ? undefined : parent.right
        anchors.rightMargin: atLeft ? 0 : sidePageNumberPadding
        anchors.left: atLeft ? parent.left : undefined
        anchors.leftMargin: atLeft ? sidePageNumberPadding : 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: bottomPageNumberPadding
        visible: usePageNumbers

        text: image.pageNumber
    }

    states:[
        State {
            when: atLeft
            AnchorChanges {
                target: pageNum
                anchors.right: undefined
                anchors.left: parent.left
            }
            PropertyChanges {
                target: pageNum
                anchors.rightMargin: 0
                anchors.leftMargin: sidePageNumberPadding
            }
        },
        State {
            when: !atLeft
            AnchorChanges {
                target: pageNum
                anchors.right: parent.right
                anchors.left: undefined
            }
            PropertyChanges {
                target: pageNum
                anchors.rightMargin: sidePageNumberPadding
                anchors.leftMargin: 0
            }
        }
    ]
}
