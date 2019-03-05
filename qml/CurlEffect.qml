import QtQuick 2.3
import QtGraphicalEffects 1.0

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

        property alias front: curlEffect.front
        property alias back: curlEffect.back
        property alias bkg: curlEffect.bkg
        property alias mask: curlEffect.mask
        property alias lShading: curlEffect.lShading
        property alias rShading: curlEffect.rShading

        property alias posX: curlEffect.posX
        property alias posY: curlEffect.posY
        property alias curlDirection: curlEffect.curlDirection
        property alias curlRadius: curlEffect.curlRadius
        property alias isMoved: curlEffect.isMoved
        property alias dTop: curlEffect.dTop
        property alias dBottom: curlEffect.dBottom
        property alias dLeft: curlEffect.dLeft
        property alias dRight: curlEffect.dRight
        property alias leftTop: curlEffect.leftTop
        property alias rightTop: curlEffect.rightTop
        property alias rightBottom: curlEffect.rightBottom
        property alias leftBottom: curlEffect.leftBottom
        property alias shadingWidth: curlEffect.shadingWidth

        mesh: GridMesh {
            resolution: Qt.size(120, 120)
        }

        vertexShader: "
        // uniform mat4 qt_Matrix - combined transformation matrix, the product of
        // the matrices from the root item to this ShaderEffect, and an orthogonal
        // projection.
        // uniform float qt_Opacity - combined opacity, the product of the opacities
        // from the root item to this ShaderEffect.
        // attribute vec4 qt_Vertex - vertex position, the to
        //                uniform highp mp-left vertex has position (0, 0),
        //                the bottom-right (width, height).
        // attribute vec2 qt_MultiTexCoord0 - texture coordinate, the top-left
        //                coordinate is (0, 0), the bottom-right (1, 1). If
        //                supportsAtlasTextures is true, coordinates will be based
        //                on position in the atlas instead.
        // attribute highp vec4 qt_Vertex;//0..width,height
        // attribute highp vec2 qt_MultiTexCoord0;//0..1
        // varying highp vec2 qt_TexCoord0;//0..1
        // uniform float posX;//0..1
        // uniform float posY;//0..1
#ifdef GL_ES
        precision highp float;
#endif

        uniform highp mat4 qt_Matrix;
        attribute highp vec4 qt_Vertex;
        attribute highp vec2 qt_MultiTexCoord0;
        varying highp vec2 qt_TexCoord0;

        uniform float width;
        uniform float height;
        uniform float posX;
        uniform float posY;
        uniform int curlDirection;
        uniform bool dTop;
        uniform bool dBottom;
        uniform bool dLeft;
        uniform bool dRight;
        uniform int leftTop;
        uniform int rightTop;
        uniform int rightBottom;
        uniform int leftBottom;
        uniform float curlRadius;
        varying float dist;

        const float PI = 3.1415926;

        // How much is lost in the curve?
        // 2 * PI * curlRadius = circumference
        float dc = curlRadius * PI * 0.5;

        // Main
        void main() {
            // default assignment
            qt_TexCoord0 = qt_MultiTexCoord0;
            gl_Position = qt_Matrix * qt_Vertex;

            float x = posX;
            x = x + dc * (dLeft ? 1.0 : -1.0);

            float y = posY;

            // variant 1
            //y = dTop ? (y > 0.5 ? 0.5 : y) : (y < 0.5 ? 0.5 : y);
            //y = y + dc * (dTop ? 1.0 : -1.0);
            //if (dLeft ? posX > 0.5 : posX < 0.5) {
            //    if(dTop) {
            //        y = y * 2.0 * (dLeft ? 1.0 - posX : posX);
            //    } else {
            //        y = y + (1.0 - 2.0 * (dLeft ? 1.0 - posX : posX)) * (1.0 - y);
            //    }
            //}
            //y = dTop ? y / 2.0 : y / 2.0 + 0.5;

            vec2 curlPosition = vec2(x, y); //curl position = cylinder position

            // Turn the curl direction into a vector.
            // simple direction calculation

            // variant 1
            //float xx = dLeft ? -x : 1.0 - x;
            //float yy = dTop ? - y : 1.0 - y;

            // variant 0
            float xx = dLeft ? -x : 1.0 - x;
            float yy = 0.5 * (dTop ? y - 0.5 : 0.5 - (1.0 - y));

            vec2 n = vec2(xx,yy);

            n = normalize(vec2(n.x, n.y));

            vec4 position = qt_Vertex;
            position.x /= width;
            position.y /= height;

            position.y = dTop ? 1.0 - position.y : position.y;
            position.x = dLeft ? 1.0 - position.x : position.x;

            vec2 w = position.xy - curlPosition;

            //dot=1 vectors coincide
            //dot=0 angle between vectors=90 degr
            //dot<0 angle between vectors>90 degr
            dist = dot(w, n);
            vec2 dv = n * (2.0 * dist - PI * curlRadius);

            // Projection angle (dr)
            float dr = dist / curlRadius;
            float s = sin(dr);
            float c = cos(dr);

            // Projection of vertex on the curl axis projected on the xy plane (proj)
            vec2 proj = position.xy - n * dist;

            // dist < 0.0 (br0) //before cylinder
            float br0 = dist < 0.0 ? 1.0 : 0.0;

            // dist > 0.0 (br1) //around and after cylinder
            float br1 = dist > 0.0 ? 1.0 : 0.0;

            // dist > PI * curlRadius (br2) //after cylinder
            // PI * curlRadius - half of cylinder perimeter
            float br2 = dist > PI * curlRadius ? 1.0 : 0.0;

            vec3 vProj = vec3(s * n.x, s * n.y, 1.0 - c) * curlRadius;
            vProj.xy += proj;

            // around cylinder
            vec4 v = mix(position, vec4(vProj, position.w), br1);

            // after cylinder
            v = mix(v, vec4(position.x - dv.x, position.y - dv.y,
                            2.0 * curlRadius, position.w), br2);

            // Scale the axis
            v.x *= width;
            v.y *= height;

            // Position the vertex.
            gl_Position = qt_Matrix * v;

            qt_TexCoord0 = qt_MultiTexCoord0;
        }
        "

        fragmentShader: "
#ifdef GL_ES
        precision highp float;
#endif

        varying vec2 qt_TexCoord0;
        uniform int curlDirection;
        uniform float posX;
        uniform float posY;
        uniform bool dTop;
        uniform bool dBottom;
        uniform bool dLeft;
        uniform bool dRight;
        uniform int leftTop;
        uniform int rightTop;
        uniform int rightBottom;
        uniform int leftBottom;
        uniform sampler2D front;
        uniform sampler2D back;
        uniform sampler2D bkg;
        uniform sampler2D mask;
        uniform sampler2D lShading;
        uniform sampler2D rShading;
        uniform lowp float qt_Opacity;
        uniform float curlRadius;
        varying float dist;
        uniform float width;
        uniform float shadingWidth;

        const float PI = 3.1415926;

        // How much is lost in the curve?
        // 2 * PI * curlRadius = circumference
        float dc = curlRadius * PI * 0.4;

        vec4 front2d(vec2 point) {
            return texture2D(front, point);
        }

        vec4 back2d(vec2 point) {
            vec2 pt = point;
            pt.x = 1.0 - pt.x;
            return texture2D(back, pt);
        }

        vec4 frontColor(vec2 point) {
            return (curlDirection == rightTop || curlDirection == leftBottom)
                ? back2d(point) : front2d(point);
        }

        vec4 backColor(vec2 point) {
            return (curlDirection == rightTop || curlDirection == leftBottom)
                ? front2d(point) : back2d(point);
        }

        vec4 mixAlphaChannels(vec4 c1, vec4 c2) {
            float a1 = c1.a;
            float a2 = c2.a;
            float a = 1.0 - (1.0 - a1) * (1.0 - a2);
            vec4 c = (c1 * a1 * (1.0 - a2) + c2 * a1) / a;
            return vec4(c.r, c.g, c.b, a);
        }

        vec2 projection (vec2 point) {
            float x = posX;
            x = x + dc * (dLeft ? 1.0 : -1.0);

            float y = posY;
            y = dTop ? (y > 0.5 ? 0.5 : y) : (y < 0.5 ? 0.5 : y);
            y = y + dc * (dTop ? 1.0 : -1.0);
            y = dTop ? y / 2.0 : y / 2.0 + 0.5;

            vec2 curlPosition = vec2(x, y); //curl position = cylinder position

            // simple direction calculation
            vec2 n;
            if (curlDirection == leftTop) n = vec2(-x, -y);
            else if (curlDirection == rightTop) n = vec2(1.0 - x, -y);
            else if (curlDirection == rightBottom) n = vec2(1.0 - x, 1.0 - y);
            else if (curlDirection == leftBottom) n = vec2(-x, 1.0 - y);
            n = normalize(vec2(n.x, n.y));

            vec2 position = point;
            position.y = dTop ? 1.0 - position.y : position.y;
            position.x = dLeft ? 1.0 - position.x : position.x;

            vec2 w = position - curlPosition;
            //dot=1 vectors coincide
            //dot=0 angle between vectors=90 degr
            //dot<0 angle between vectors>90 degr
            float dist = dot(w, n);
            vec2 dv = n * (2.0 * dist - PI * curlRadius);

            // Projection angle (dr)
            float dr = dist / curlRadius;
            float s = sin(dr);
            float c = cos(dr);

            // Projection of vertex on the curl axis projected on the xy plane (proj)
            vec2 proj = position.xy - n * dist;

            // dist < 0.0 (br0) //before cylinder
            float br0 = dist < 0.0 ? 1.0 : 0.0;

            // dist > 0.0 (br1) //around and after cylinder
            float br1 = dist > 0.0 ? 1.0 : 0.0;

            // dist > PI * curlRadius (br2) //after cylinder
            // PI * curlRadius - half of cylinder perimeter
            float br2 = dist > PI * curlRadius ? 1.0 : 0.0;

            vec3 vProj = vec3(s * n.x, s * n.y, 1.0 - c) * curlRadius;
            vProj.xy += proj;

            // around cylinder
            vec2 v = mix(position, vProj.xy, br1);

            // after cylinder
            v = mix(v, vec2(position.x - dv.x, position.y - dv.y), br2);

            return v;
        }

        // Main
        void main() {
            vec2 point = qt_TexCoord0;
            vec4 color = front2d(point);

            // default assignment
            gl_FragColor = qt_Opacity * color;

            point.y = dTop ? 1.0 - point.y : point.y;
            point.x = dLeft ? 1.0 - point.x : point.x;

            vec4 bcolor = texture2D(bkg, vec2(point.x / 2.0 + (dLeft ? 0.0 : 0.5), point.y));
            vec4 mcolor = texture2D(mask, vec2(point.x / 2.0 + (dLeft ? 0.0 : 0.5), point.y));
            color = gl_FrontFacing ? frontColor(point) : backColor(point);

            if (color.a == 0.0) { // background for transparent area
                color = bcolor;
            }

            // dist < 0.0 - before cylinder
            // dist between 0.0 and PI * curlRadius - around cylinder
            // dist > PI * curlRadius - after cylinder

            float sharpness = 3.0;
            vec4 shadowcolor = vec4(0.0, 0.0, 0.0, 1.0); // opaque black
            float shadowAmount; // how much shadows we want
            if (dist < 0.0) {
                // draw corner shadow before cylinder
                // TODO: check if here projection of point (corner - shadowAmount) ??

            } else {
                if (dist >= PI * curlRadius / 2.0 - 0.01) {
                    // curl shadow
                    // draw cylinder shadow after cylinder
                    // from visible part of cylinder to shadowAmount

                    float dist = dist;
                    float w = 1.2 * PI * curlRadius;
                    // shadow at start
                    vec4 shadowcolor = vec4(0.0, 0.0, 0.0, 1.0); // opaque black
                    float sharpness = 1.0;
                    float shadowAmount = w * 0.7;
                    if (dist <= shadowAmount) {
                        float dd = pow(0.7 * (1.0 - dist / shadowAmount), sharpness);
                        color = ((shadowcolor - color) * dd) + color;
                    }

                    // brightness
                    shadowcolor = vec4(1.0, 1.0, 1.0, 1.0); // opaque white
                    shadowAmount = w * 0.25;
                    if (dist < shadowAmount) {
                        color = mix(color, shadowcolor, 0.2 * dist / shadowAmount);
                    } else if (dist >= shadowAmount && dist <= shadowAmount * 2.0) {
                        color = mix(color, shadowcolor, 0.2);
                    } else if (dist > shadowAmount * 2.0 && dist <= shadowAmount * 3.0) {
                        color = mix(color, shadowcolor, 0.2 * (1.0 - (dist - shadowAmount * 2.0) / shadowAmount));
                    }

                    // shadows
                    shadowcolor = vec4(0.0, 0.0, 0.0, 1.0);
                    sharpness = 1.0;
                    shadowAmount = w * 0.09;
                    float startAt = w * 0.75;
                    float gap = w * 0.07;
                    if (dist >= startAt && dist <= startAt + shadowAmount) {
                        float dd = pow(0.01 * ((dist - startAt) / shadowAmount), sharpness);
                        color = ((shadowcolor - color) * dd) + color;
                    } else if (dist >= startAt + shadowAmount && dist <= startAt + shadowAmount + gap) {
                        float dd = pow(0.01, sharpness);
                        color = ((shadowcolor - color) * dd) + color;
                    } else if (dist >= startAt + shadowAmount + gap  && dist <= w) {
                        float dd = pow(0.01 * (1.0 - (dist - (startAt + shadowAmount + gap)) / shadowAmount), sharpness);
                        color = ((shadowcolor - color) * dd) + color;
                    }
                }
            }

            // shadow between pages
            if (dLeft) {
                if (point.x >= 1.0 - shadingWidth) {
                    vec4 scolor = texture2D(lShading,
                        vec2((point.x - (1.0 - shadingWidth)) / shadingWidth, point.y));
                    color = mixAlphaChannels(color, scolor);
                }
            } else {
                if (point.x <= shadingWidth) {
                    vec4 scolor = texture2D(rShading, vec2((point.x) / shadingWidth, point.y));
                    color = mixAlphaChannels(color, scolor);
                }
            }

            color = color * mcolor.a; // apply mask
            color = mixAlphaChannels(bcolor, color); // apply background

            gl_FragColor = color;
        }
    "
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
        samples: 32.0
        color: "#80000000"
    }

    ShaderEffect {
        anchors.fill: curl
        z: curl.z - 1

        property var front: ShaderEffectSource {
            sourceItem: dropShadow
        }
        property alias mask: curlEffect.mask
        property alias dLeft: curlEffect.dLeft

        fragmentShader: "
#ifdef GL_ES
        precision highp float;
#endif

        varying vec2 qt_TexCoord0;
        uniform sampler2D front;
        uniform sampler2D mask;
        uniform lowp float qt_Opacity;
        uniform bool dLeft;

        void main() {
            vec2 point = qt_TexCoord0;
            vec4 color = texture2D(front, point);
            vec4 mcolor = texture2D(mask, vec2(point.x / 2.0 + (dLeft ? 0.0 : 0.5), point.y));
            gl_FragColor = qt_Opacity * color * mcolor.a;
        }
        "
    }
}
