import QtQuick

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
    property real ratLeft: atLeft ? 1.0 : 0.0
    property bool atLeft: true

    fragmentShader: "qrc:/shaders/pageshader.frag.qsb"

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
