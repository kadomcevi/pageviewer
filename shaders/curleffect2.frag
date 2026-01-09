#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {                                       
    mat4 qt_Matrix;
    float qt_Opacity;

    float rLeft;
};
 
layout(binding = 1) uniform sampler2D front;
layout(binding = 2) uniform sampler2D mask;

void main(void) {
    vec2 point = qt_TexCoord0;
    vec4 color = texture(front, point);
    vec4 mcolor = texture(mask, vec2(point.x / 2.0 + ((rLeft == 1.0) ? 0.0 : 0.5), point.y));
    fragColor = qt_Opacity * color * mcolor.a;
}

