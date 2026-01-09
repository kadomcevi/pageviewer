import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: curlEffect

    state: "ready"

    signal ready()

    property variant front
    property variant back
    property variant bkg
    property variant mask
    property variant lShading
    property variant rShading

    property real posX: 0  // 0..1
    property real posY: 0  // 0..1
    property int curlDirection: rightTop
    property real maxCurlRadius: cylRadius
    readonly property real startCurlRadius: startRadius
    readonly property real lowLimit: lowRadiusLimit
    readonly property real highLimit: highRadiushLimit
    property real curlRadius: startCurlRadius
    readonly property bool isMoved: state == "move"
    readonly property bool isReady: state == "ready"
    readonly property bool dTop: curlDirection == leftTop || curlDirection == rightTop
    readonly property bool dBottom: curlDirection == rightBottom || curlDirection == leftBottom
    readonly property bool dLeft: curlDirection == leftTop || curlDirection == leftBottom
    readonly property bool dRight: curlDirection == rightTop || curlDirection == rightBottom
    readonly property int leftTop: 0
    readonly property int rightTop: 1
    readonly property int rightBottom: 2
    readonly property int leftBottom: 3
    property real shadingWidth: 0.1

    function startMove(direction, topCorner) {
        front.hideSource = true;
        curlDirection = (direction < 0)
                ? (topCorner ? leftTop : leftBottom)
                : (topCorner ? rightTop : rightBottom)
        state = "move";
        curlRadius = startCurlRadius;
    }

    function stopMove() {
        if (isMoved) {
            if (posX > 0 && posX < 1)
                state = "stopMove";
            else
                state = "ready";
        }
    }

    function nextPage() {
        if (isMoved) state = "turn";
    }

    function demoPage() {
        if (isMoved) state = "demo";
    }

    function calculateCurlRadius() {
        if (dLeft ? (posX >= lowLimit && posX <= highLimit)
                  : (posX <= 1 - lowLimit && posX >= 1 - highLimit)) {
            curlRadius = maxCurlRadius;
            return;
        }

        var dx;
        if (dLeft) {
            if (posX < lowLimit) {
                dx = posX / lowLimit;
                curlRadius = (maxCurlRadius - startCurlRadius) * dx + startCurlRadius;
            } else {
                dx = (1 - posX) / (1 - highLimit)
                curlRadius = maxCurlRadius * dx;
            }
        } else {
            if (posX > 1 - lowLimit) {
                dx = (1 - posX) / lowLimit;
                curlRadius = (maxCurlRadius - startCurlRadius) * dx + startCurlRadius;
            } else {
                dx = posX / (1 - highLimit)
                curlRadius = maxCurlRadius * dx;
            }
        }
    }

    onPosXChanged: calculateCurlRadius()

    states: [
        State {
            name: "ready"
            PropertyChanges {
                target: curlEffect;
            }
        },
        State {
            name: "turn"
            PropertyChanges {
                target: curlEffect;
                posX: dRight ? 0.0 : 1.0
                //posY: dBottom ? 1.0 : 0.0 // variant 1
                posY: 0.5 // variant 0
                //curlRadius: 0.0 //variant 1
            }
        },
        State {
            name: "demo"
            PropertyChanges {
                target: curlEffect;
                posX: dRight ? 0.7 : 0.3
                posY: 0.5
            }
        },
        State {
            name: "move"
        },
        State {
            name: "stopMove"
            PropertyChanges {
                target: curlEffect;
                posX: dLeft ? 0.0 : 1.0
                //posY: dTop ? 0.0 : 1.0 // variant 1
                posY: 0.5 // variant 0
            }
        }
    ]

    transitions: [
        Transition {
            to: "ready"
            ScriptAction {
                script: {
                    state = "ready";
                    curlEffect.ready();
                }
            }
        },
        Transition {
            to: "turn"
            SequentialAnimation {
                NumberAnimation {
                    target: curlEffect
                    //properties: "posX, posY, curlRadius" // variant 1
                    properties: "posX, posY" // variant 0
                    duration: 800
                }
                ScriptAction {
                    script: {
                        state = "ready";
                    }
                }
            }
        },
        Transition {
            to: "demo"
            SequentialAnimation {
                NumberAnimation {
                    target: curlEffect
                    properties: "posX, posY"
                    duration: 800
                }
                ScriptAction {
                    script: {
                        state = "stopMove";
                    }
                }
            }
        },
        Transition {
            to: "move"
        },
        Transition {
            to: "stopMove"
            SequentialAnimation {
                NumberAnimation {
                    target: curlEffect
                    properties: "posX, posY"
                    duration: 300
                }
                ScriptAction {
                    script: {
                        state = "ready";
                    }
                }
            }
        }
    ]

    ShaderEffect {
        id: curl
        anchors.fill: parent

        property alias posX: curlEffect.posX
        property alias posY: curlEffect.posY
        property alias curlDirection: curlEffect.curlDirection
        property alias curlRadius: curlEffect.curlRadius
        property alias isMoved: curlEffect.isMoved
        property real rTop: curlEffect.dTop ? 1.0 : 0.0
        property real rBottom: curlEffect.dBottom ? 1.0 : 0.0
        property real rLeft: curlEffect.dLeft ? 1.0 : 0.0
        property real rRight: curlEffect.dRight ? 1.0 : 0.0
        property alias leftTop: curlEffect.leftTop
        property alias rightTop: curlEffect.rightTop
        property alias rightBottom: curlEffect.rightBottom
        property alias leftBottom: curlEffect.leftBottom
        property alias shadingWidth: curlEffect.shadingWidth
        property real rwidth: width
        property real rheight: height

        property alias front: curlEffect.front
        property alias back: curlEffect.back
        property alias bkg: curlEffect.bkg
        property alias mask: curlEffect.mask
        property alias lShading: curlEffect.lShading
        property alias rShading: curlEffect.rShading

        mesh: GridMesh {
            resolution: Qt.size(120, 120)
        }
        vertexShader: "qrc:/shaders/curleffect1.vert.qsb"
        fragmentShader: "qrc:/shaders/curleffect1.frag.qsb"
    }

    DropShadow {
        id: dropShadow
        anchors.fill: curl
        visible: false
        z: curl.z - 1
        source: curl
        horizontalOffset: dRight ? 4 : -4;
        verticalOffset: dTop ? -4 : 4;
        radius: 16.0
        color: "#80000000"
        antialiasing: true
        transparentBorder: true
    }

    ShaderEffect {
        anchors.fill: curl
        z: curl.z - 1

        property var front: ShaderEffectSource {
            sourceItem: dropShadow
        }
        property alias mask: curlEffect.mask
        property real rLeft: dLeft ? 1.0 : 0.0
        property alias dLeft: curlEffect.dLeft

        fragmentShader: "qrc:/shaders/curleffect2.frag.qsb"
    }
}
