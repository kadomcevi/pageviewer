import QtQuick

Item {
    id: viewer

    // Parameters
    property int leftTextPagePadding: 50
    property int rightTextPagePadding: 50
    property int topTextPagePadding: 50
    property int bottomTextPagePadding: 50
    property int sidePageNumberPadding: 50
    property int bottomPageNumberPadding: 35
    property int pageLeftRightPadding: 5
    property real cylRadius: 0.2
    property real startRadius: 0.04
    property real lowRadiusLimit: 0.15
    property real highRadiushLimit: 0.5
    property bool usePageNumbers: true
    property string textPageBackgroundColor: "#f7f7f7"
    property string textPageBackgroundImage: ""

    // Private
    property variant model: []
    property int currentIndex: illegalIndex
    property int previousIndex
    property int nextIndex
    property int targetIndex
    property int lazyIndex: illegalIndex
    readonly property int illegalIndex: -1
    readonly property int firstIndex: 0
    readonly property int lastIndex: model.length - 2 - (model.length & 1)

    property real actionZone: 0.3  // when page will be curl starting (0..1)
    property real deltaX: 0
    property real shadingWidth: 0.1 // 1/10 of book width

    property bool moveToNext: true

    property string backgroundImage: "qrc:/images/opened-book.png"
    property string backgroundImageMask: "qrc:/images/opened-book_mask.png"
    property string leftShadingImage: "qrc:/images/shading-left.png"
    property string rightShadingImage: "qrc:/images/shading-right.png"

    property alias frontAtLeft: curlEffect.frontAtLeft
    property alias dTop: curlEffect.dTop
    property alias dBottom: curlEffect.dBottom
    property alias dLeft: curlEffect.dLeft
    property alias dRight: curlEffect.dRight
    property alias leftTop: curlEffect.leftTop
    property alias rightTop: curlEffect.rightTop
    property alias rightBottom: curlEffect.rightBottom
    property alias leftBottom: curlEffect.leftBottom

    function getIndex(step) {
        var nextIndex = currentIndex + step;
        return  nextIndex < 0 || nextIndex >= model.length ? currentIndex : nextIndex;
    }

    function curlStartMove(topCorner) {
        if (!model || !model.length)
            return;
        if (lazyIndex >= 0 || !curlEffect.isReady)
            return;
        moveToNext = deltaX > 0;
        curlEffect.visible = true;
        if (deltaX < 0) {
            curlEffect.anchors.leftMargin = 0;
            curlEffect.anchors.rightMargin = viewer.width / 2;
            leftTopPage.visible = false;
        } else {
            curlEffect.anchors.leftMargin = viewer.width / 2;
            curlEffect.anchors.rightMargin = 0;
            rightTopPage.visible = false;
        }
        targetIndex = (deltaX > 0) ? nextIndex : previousIndex;
        curlEffect.prepareToMove(deltaX);
        curlEffect.startMove(deltaX, topCorner);
    }

    function curlNextPage(direction) {
        switch (direction) {
        case 1:  lazyIndex = getIndex(2); break;
        case -1: lazyIndex = getIndex(-2); break;
        default: return;
        }
        curlEffect.nextPage();
    }

    function curlDemoPage() {
        curlEffect.demoPage();
    }

    onModelChanged: {
        if (model.length) {
            leftPage.setModel(model);
            rightPage.setModel(model)
            currentIndex = firstIndex;
        }
    }

    onCurrentIndexChanged: {
        previousIndex = getIndex(-2);
        nextIndex = getIndex(2);
        targetIndex = nextIndex;
        leftPage.indexChanged();
        rightPage.indexChanged();
    }


    CurlEffect {
        id: curlEffect
        anchors.fill: viewer

        visible: false

        shadingWidth: viewer.shadingWidth * 2
        front: ShaderEffectSource {
            hideSource: false
            visible: false
            sourceItem: frontImage
        }
        back: ShaderEffectSource {
            visible: false
            hideSource: true
            sourceItem: backImage
        }
        bkg: Image { source: backgroundImage }
        mask: Image { source: backgroundImageMask }
        lShading: Image { source: leftShadingImage }
        rShading: Image { source: rightShadingImage }

        z: 9

        property bool frontAtLeft: true

        function isValidFrontIndex(index) {
            return (index >= 0) && model && (index < model.length);
        }

        function isValidBackIndex(index) {
            return (index >= -1) && model && (index <= model.length);
        }

        function prepareToMove(direction) {
            const frontIndex = direction > 0 ? currentIndex + 1 : currentIndex;
            if (isValidFrontIndex(frontIndex)) {
                if (model[frontIndex][2]) {
                    frontText.description = model[frontIndex][2];
                    frontText.title = model[frontIndex][3] || "";
                    frontText.pageNumber = Number(frontIndex + 1).toLocaleString();
                    front.sourceItem = frontText;
                } else {
                    frontImage.source = model[frontIndex][0];
                    frontImage.fillMode = model[frontIndex][1] >= 0
                        ? model[frontIndex][1] : Image.PreserveAspectCrop;
                    frontImage.pageNumber = Number(frontIndex + 1).toLocaleString();
                    front.sourceItem = frontImage;
                }
            }

            const backIndex = direction > 0 ? currentIndex + 2 : currentIndex - 1;
            if (isValidBackIndex(backIndex)) {
                if (backIndex === -1 || backIndex >= model.length) {
                    // fictive first and last text pages
                    backText.description = "";
                    backText.title = "";
                    backText.pageNumber = "";
                    back.sourceItem = backText;
                } else if (model[backIndex][2]) {
                    backText.description = model[backIndex][2];
                    backText.title = model[backIndex][3] || "";
                    backText.pageNumber = Number(backIndex + 1).toLocaleString();
                    back.sourceItem = backText;
                } else {
                    backImage.source = model[backIndex][0];
                    backImage.fillMode = model[backIndex][1] >= 0
                            ? model[backIndex][1] : Image.PreserveAspectCrop;
                    backImage.pageNumber = Number(backIndex + 1).toLocaleString();
                    back.sourceItem = backImage;
                }
            }

            frontAtLeft = direction < 0;
        }

        onReady: {
            if (lazyIndex >= firstIndex) {
                currentIndex = lazyIndex;
                lazyIndex = illegalIndex;
            }
            curlEffect.visible = false;
            front.hideSource = false;
            leftTopPage.visible = true;
            rightTopPage.visible = true;
        }

        PageViewerImagePage {
            id: frontImage
            anchors.fill: parent
            visible: false
            atLeft: frontAtLeft
        }

        PageViewerImagePage {
            id: backImage
            anchors.fill: parent
            visible: false
            atLeft: !frontAtLeft
        }

        PageViewerTextPage {
            id: frontText
            anchors.fill: parent
            visible: false
            atLeft: frontAtLeft
        }

        PageViewerTextPage {
            id: backText
            anchors.fill: parent
            visible: false
            atLeft: !frontAtLeft
        }
    }


    Item {
        id: leftPage
        anchors.fill: viewer
        anchors.rightMargin: viewer.width / 2

        function setModel(model) {
            leftBackPage.model = model;
            leftTopPage.model = model;
        }

        function indexChanged() {
            leftBackPage.indexChanged(currentIndex - 2);
            leftTopPage.indexChanged(currentIndex);
        }

        PageShader {
            id: leftBackPage
            z: curlEffect.z - 2
            bkg: Image { source: backgroundImage }
            mask: Image { source: backgroundImageMask }
            shading: Image { source: leftShadingImage }
            shadingWidth: viewer.shadingWidth * 2
            model: viewer.model
            atLeft: true
        }

        PageShader {
            id: leftTopPage
            z: curlEffect.z - 1
            bkg: Image { source: backgroundImage }
            mask: Image { source: backgroundImageMask }
            shading: Image { source: leftShadingImage }
            shadingWidth: viewer.shadingWidth * 2
            model: viewer.model
            atLeft: true
        }
    }

    Item {
        id: rightPage
        anchors.fill: viewer
        anchors.leftMargin: viewer.width / 2

        function setModel(model) {
            rightBackPage.model = model;
            rightTopPage.model = model;
        }

        function indexChanged() {
            rightBackPage.indexChanged(currentIndex + 3);
            rightTopPage.indexChanged(currentIndex + 1);
        }

        PageShader {
            id: rightBackPage
            z: curlEffect.z - 2
            bkg: Image { source: backgroundImage }
            mask: Image { source: backgroundImageMask }
            shading: Image { source: rightShadingImage }
            shadingWidth: viewer.shadingWidth * 2
            model: rightPage.model
            atLeft: false
        }

        PageShader {
            id: rightTopPage
            z: curlEffect.z - 1
            bkg: Image { source: backgroundImage }
            mask: Image { source: backgroundImageMask }
            shading: Image { source: rightShadingImage }
            shadingWidth: viewer.shadingWidth * 2
            model: rightPage.model
            atLeft: false
        }
    }

    SequentialAnimation {
        id: curlAnimation
        running: model.length > 2;

        function cancel() {
            running = false;
            stop();
        }

        onStopped: curlEffect.state = "ready";

        PauseAnimation { duration: 1000 }
        ScriptAction {
            script: {
                deltaX = 1;
                curlEffect.posX = 1.0;
                curlEffect.posY = 1.0;
                curlStartMove(false);
            }
        }
        NumberAnimation {
            target: curlEffect
            properties: "posX,posY"
            to: 0.9
            duration: 1000
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: curlEffect
            properties: "posX,posY"
            to: 1.0
            duration: 1000
            easing.type: Easing.InQuad
        }
        ScriptAction {
            script: {
                curlEffect.stopMove();
            }
        }
    }

    Item {
        anchors.fill: viewer
        anchors.leftMargin: -dx
        anchors.rightMargin: anchors.leftMargin

        property alias dx: curlMouseArea.dx

        MouseArea {
            id: curlMouseArea
            anchors.fill: parent

            property real dx: viewer.anchors.leftMargin
            property real curX: 0
            property real curY: 0
            property alias posX: curlEffect.posX
            property alias posY: curlEffect.posY
            property alias dir: curlEffect.curlDirection
            property bool curlRequest: false
            property bool isCanceled: false

            onPositionChanged: function (mouse){
                if (curlRequest) {
                    deltaX = curX - mouse.x;
                    if (deltaX && curlEffect.isReady)  {
                        if (deltaX < 0 ? (posX > 0 && posX < actionZone)
                                       : (posX < 1 && posX > 1 - actionZone)) {
                            curlRequest = false;
                            curlStartMove(mouse.y < height / 2);
                        }
                    }
                    setCurlPos(mouse, deltaX);
                }

                if (!curlEffect.isMoved)
                    return;

                if (!isMovingAllowed()) {
                    isCanceled = true;
                    released(mouse);
                    return;
                }

                setCurlPos(mouse, deltaX);

                if (posY > 0.5 && dTop) {
                    dir = dLeft ? leftBottom : rightBottom
                } else if (posY < 0.5 && dBottom) {
                    dir = dLeft ? leftTop : rightTop
                }

                if (posX && (dRight ? posX < 0.25 : posX > 0.75)){
                    isCanceled = false;
                    released(mouse);
                }
            }

            onPressed: function(mouse) {
                curlAnimation.cancel();
                if (curlEffect.isReady) {
                    curX = mouse.x;
                    curY = mouse.y;
                    posX = 0;
                    posY = 0;
                    curlRequest = true;
                }
            }

            onReleased: function(mouse) {
                curlRequest = false;
                if (!curlEffect.isMoved)
                    return;

                if (isCanceled) {
                    curlEffect.stopMove();
                    return;
                }

                if (dRight ? (posX < 1 - 0.3) : (posX > 0.3)) {
                    curlNextPage(dRight ? 1 : -1);
                } else {
                    curlEffect.stopMove();
                }
            }

            onDoubleClicked: function(mouse) {
                if (curlEffect.isReady) {
                    deltaX = mouse.x < width / 2 ? -1 : 1;
                    posX = deltaX > 0 ? 1 : 0;
                    posY = 1;

                    curlStartMove(false);

                    if (deltaX < 0 ? (currentIndex == firstIndex)
                                   : currentIndex == lastIndex) {
                        curlDemoPage();
                    } else {
                        curlNextPage(deltaX);
                    }

                    released(mouse);
                }
            }

            function setCurlPos(mouse, delta) {
                curX = mouse.x;
                curY = mouse.y;
                posX = (curX - dx) / (width - dx * 2);
                posY = curY / height;
            }

            function isMovingAllowed() {
                if (dLeft && currentIndex == firstIndex && posX > 0.3)
                    return false;

                if (dRight && currentIndex == lastIndex && posX < 1 - 0.3)
                    return false;

                if (posX <= 0 | posX >= 1 || posY <= 0 || posY >= 1)
                    return false;

                return true;
            }
        }
    }
}
