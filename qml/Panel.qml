import QtQuick 2.0

Item {
    id: panel

    property variant model: [
//  Image page: [Image FileName, Image FillMode, undefined, undefined]
//  Text page:  [undefined, undefined, Detail Text, Title]
//  Empty Page: ["", undefined, undefined, undefined]
        ["qrc:/images/image1.jpg", Image.PreserveAspectFit, undefined, undefined],
        ["", undefined, undefined, undefined],
        ["", undefined, testText, "Title"],
        ["qrc:/images/image2.png", Image.PreserveAspectFit, undefined, undefined],
        ["", undefined, testText, "Title"],
        ["qrc:/images/stars.jpg", Image.Stretch, undefined, undefined]
    ]
    readonly property string testText:
        "Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed"
        +" diam nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam"
        +" erat volutpat. Ut wisi enim ad minim veniam, quis nostrud exerci tation"
        +" ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat. "
        +"Duis autem vel eum iriure dolor in hendrerit in vulputate velit esse "
        +"molestie consequat, vel illum dolore eu feugiat nulla facilisis at "
        +"vero eros et accumsan et iusto odio dignissim qui blandit praesent "
        +"luptatum zzril delenit augue duis dolore te feugait nulla facilisi. "
        +"Nam liber tempor cum soluta nobis eleifend option congue nihil imperdiet "
        +"doming id quod mazim placerat facer possim assum. Typi non habent "
        +"claritatem insitam; est usus legentis in iis qui facit eorum "
        +"claritatem. Investigationes demonstraverunt lectores legere "
        +"me lius quod ii legunt saepius. Claritas est etiam processus dynamicus, "
        +"qui sequitur mutationem consuetudium lectorum. Mirum est notare quam "
        +"littera gothica, quam nunc putamus parum claram, anteposuerit "
        +"litterarum formas humanitatis per seacula quarta decima et quinta "
        +"decima. Eodem modo typi, qui nunc nobis videntur parum clari, "
        +"fiant sollemnes in futurum."
    property int aspectRatio: 4
    /*
            0 - 4:3
            1 - 3:4
            2 - 1:1
            3 - 3:2
            4 - 2:3
            5 - 16:9
            6 - 9:16
    */

    property alias leftTextPagePadding: pageViewer.leftTextPagePadding
    property alias rightTextPagePadding: pageViewer.rightTextPagePadding
    property alias topTextPagePadding: pageViewer.topTextPagePadding
    property alias bottomTextPagePadding: pageViewer.bottomTextPagePadding
    property alias sidePageNumberPadding: pageViewer.sidePageNumberPadding
    property alias bottomPageNumberPadding: pageViewer.bottomPageNumberPadding
    property alias pageLeftRightPadding: pageViewer.pageLeftRightPadding
    property alias cylRadius: pageViewer.cylRadius
    property alias startRadius: pageViewer.startRadius
    property alias lowRadiusLimit: pageViewer.lowRadiusLimit
    property alias highRadiushLimit: pageViewer.highRadiushLimit
    property alias usePageNumbers: pageViewer.usePageNumbers
    property alias textPageBackgroundColor: pageViewer.textPageBackgroundColor
    property alias textPageBackgroundImage: pageViewer.textPageBackgroundImage

    PageViewer {
        id: pageViewer

        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: (panel.width - width) / 2

        width: bookWidth / pageAspectRatio > panel.height
               ? panel.height * pageAspectRatio : bookWidth
        height: bookWidth / pageAspectRatio > panel.height
                ? panel.height : bookWidth / pageAspectRatio

        readonly property int bookWidth: panel.width * (1 - pageLeftRightPadding / 50)

        property real pageAspectRatio: {
            switch (aspectRatio) {
            case 0: return 2.666667; // 4:3
            case 1: return 1.499999; // 3:4
            case 2: return 2.0; // 1:1
            case 3: return 3.0; // 3:2
            case 4: return 1.33333; // 2:3
            case 5: return 3.555556; // 16:9
            case 6: return 1.125; // 9:16
            }
            return 2.666667; // 4:3
        }

        Component.onCompleted: {
            model = panel.model;
        }
    }
}
