import QtQuick 2.3

ShaderEffect {
    id: shaderEffect
    anchors.fill: parent
    visible: true

    property variant bkg
    property variant mask
    property variant src: ShaderEffectSource {
        anchors.fill: parent
        hideSource: true
        sourceItem: image
    }
    property variant shading
    property real shadingWidth: 0
    property variant model: []
    property bool atLeft: true

    fragmentShader: "
#ifdef GL_ES
           precision highp float;
#endif
            varying vec2 qt_TexCoord0;
            uniform sampler2D bkg;
            uniform sampler2D mask;
            uniform sampler2D src;
            uniform sampler2D shading;
            uniform lowp float qt_Opacity;
            uniform float shadingWidth;
            uniform bool atLeft;

            vec4 mixAlphaChannels(vec4 c1, vec4 c2) {
                float a1 = c1.a;
                float a2 = c2.a;
                float a = 1.0 - (1.0 - a1) * (1.0 - a2);
                vec4 c = (c1 * a1 * (1.0 - a2) + c2 * a1) / a;
                return vec4(c.r, c.g, c.b, a);
            }

            void main() {
                vec2 point = qt_TexCoord0;
                vec4 color = texture2D(src, point);
                vec4 bcolor = texture2D(bkg, vec2(point.x / 2.0 + (atLeft ? 0.0 : 0.5), point.y));
                vec4 mcolor = texture2D(mask, vec2(point.x / 2.0 + (atLeft ? 0.0 : 0.5), point.y));
                if (color.a == 0.0) { // background for transparent area
                    color = bcolor;
                }
                if (atLeft ? point.x >= 1.0 - shadingWidth : point.x <= shadingWidth) {
                    vec4 scolor = texture2D(shading,
                        vec2((point.x - (atLeft ? 1.0 - shadingWidth : 0.0)) / shadingWidth, point.y));
                    color = mixAlphaChannels(color, scolor); // apply shading
                }
                color = color * mcolor.a; // apply mask
                color = mixAlphaChannels(bcolor, color); // apply background
                gl_FragColor = color * qt_Opacity;
            }
        "

    function isValidIndex(index) {
        return (index >= 0) && model && (index < model.length);
    }

    function indexChanged(idx) {
        if (!isValidIndex(idx)) {
            opacity = 0.0;
            return;
        }

        opacity = 1.0;

        if (model[idx][2]) {
            text.description = model[idx][2];
            text.title = model[idx][3] || "";
            text.pageNumber = Number(idx + 1).toLocaleString();
            image.visible = false;
            src.sourceItem = text;
        } else {
            image.source = model[idx][0];
            image.fillMode = model[idx][1] >= 0
                ? model[idx][1] : Image.PreserveAspectCrop;
            image.pageNumber = Number(idx + 1).toLocaleString();
            image.visible = true;
            src.sourceItem = image;
        }
    }

    PageViewerImagePage {
        id: image
        anchors.fill: parent
        atLeft: shaderEffect.atLeft
    }

    PageViewerTextPage {
        id: text
        anchors.fill: parent
        visible: !image.visible
        atLeft: shaderEffect.atLeft
    }
}
