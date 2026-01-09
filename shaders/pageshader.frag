#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {                                       
    mat4 qt_Matrix;
    float qt_Opacity;

    float shadingWidth;
    float ratLeft;
};
 
layout(binding = 1) uniform sampler2D bkg;
layout(binding = 2) uniform sampler2D mask;
layout(binding = 3) uniform sampler2D src;
layout(binding = 4) uniform sampler2D shading;

vec4 mixAlphaChannels(vec4 c1, vec4 c2) {
    float a1 = c1.a;
    float a2 = c2.a;
    float a = 1.0 - (1.0 - a1) * (1.0 - a2);
    vec4 c = (c1 * a1 * (1.0 - a2) + c2 * a1) / a;
    return vec4(c.r, c.g, c.b, a);
}

void main(void) {
    vec2 point = qt_TexCoord0;
    vec4 color = texture(src, point);
    vec4 bcolor = texture(bkg, vec2(point.x / 2.0 + ((ratLeft == 1.0) ? 0.0 : 0.5), point.y));
    vec4 mcolor = texture(mask, vec2(point.x / 2.0 + ((ratLeft == 1.0) ? 0.0 : 0.5), point.y));
    if (color.a == 0.0) { // background for transparent area
        color = bcolor;
    }
    if ((ratLeft == 1.0) ? point.x >= 1.0 - shadingWidth : point.x <= shadingWidth) {
        vec4 scolor = texture(shading,
                                vec2((point.x - ((ratLeft == 1.0) ? 1.0 - shadingWidth : 0.0)) / shadingWidth, point.y));
        color = mixAlphaChannels(color, scolor); // apply shading
    }
    color = color * mcolor.a; // apply mask
    color = mixAlphaChannels(bcolor, color); // apply background
    fragColor = color * qt_Opacity;
}

