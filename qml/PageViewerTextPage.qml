import QtQuick 2.3

Item {
    id: textPage

    property alias title: titleLabel.text
    property alias description: text.text
    property string pageNumber: ""
    property bool atLeft: true

    Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: textPageBackgroundImage
    }

    Rectangle {
        anchors.fill: parent
        color: textPageBackgroundImage ? "transparent" : textPageBackgroundColor
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: leftTextPagePadding
        anchors.rightMargin: rightTextPagePadding
        anchors.topMargin: topTextPagePadding
        anchors.bottomMargin: bottomTextPagePadding
                              + (usePageNumbers ? bottomPageNumberPadding : 0)
        Text {
            id: titleLabel
            width: parent.width

            color: "black"
            font.pixelSize: 40
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            fontSizeMode: Text.FixedSize
        }

        Text {
            id: text
            anchors.top: title ? titleLabel.bottom : parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.topMargin: title ? 5 : 0
            clip: true
            color: "black"
            font.pixelSize: 18

            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            fontSizeMode: Text.FixedSize
        }
    }

    PageNumText {
        id: pageNum
        anchors.bottom: parent.bottom
        anchors.bottomMargin: bottomPageNumberPadding
        visible: usePageNumbers

        text: textPage.pageNumber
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
