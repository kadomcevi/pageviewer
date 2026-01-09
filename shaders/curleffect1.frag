#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 1) in float dist;

layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {                                       
    mat4 qt_Matrix;
    float qt_Opacity;

    float posX;
    float posY;
    int curlDirection;
    float curlRadius;
    float rTop;
    float rBottom;
    float rLeft;
    float rRight;
    int leftTop;
    int rightTop;
    int rightBottom;
    int leftBottom;
    float shadingWidth;
    float rwidth;
    float rheight;
};
 
layout(binding = 1) uniform sampler2D front;
layout(binding = 2) uniform sampler2D back;
layout(binding = 3) uniform sampler2D bkg;
layout(binding = 4) uniform sampler2D mask;
layout(binding = 5) uniform sampler2D lShading;
layout(binding = 6) uniform sampler2D rShading;

const float PI = 3.1415926;

vec4 front2d(vec2 point) {
    return texture(front, point);
}

vec4 back2d(vec2 point) {
    vec2 pt = point;
    pt.x = 1.0 - pt.x;
    return texture(back, pt);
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
    // How much is lost in the curve?
    // 2 * PI * curlRadius = circumference
    float dc = curlRadius * PI * 0.4;

    x = x + dc * ((rLeft == 1.0) ? 1.0 : -1.0);

    float y = posY;
    y = (rTop == 1.0) ? (y > 0.5 ? 0.5 : y) : (y < 0.5 ? 0.5 : y);
    y = y + dc * ((rTop == 1.0) ? 1.0 : -1.0);
    y = (rTop == 1.0) ? y / 2.0 : y / 2.0 + 0.5;

    vec2 curlPosition = vec2(x, y); //curl position = cylinder position

    // simple direction calculation
    vec2 n;
    if (curlDirection == leftTop) n = vec2(-x, -y);
    else if (curlDirection == rightTop) n = vec2(1.0 - x, -y);
    else if (curlDirection == rightBottom) n = vec2(1.0 - x, 1.0 - y);
    else if (curlDirection == leftBottom) n = vec2(-x, 1.0 - y);
    n = normalize(vec2(n.x, n.y));

    vec2 position = point;
    position.y = (rTop == 1.0) ? 1.0 - position.y : position.y;
    position.x = (rLeft == 1.0) ? 1.0 - position.x : position.x;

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

void main(void) {
    vec2 point = qt_TexCoord0;
    vec4 color = front2d(point);

    point.y = (rTop == 1.0) ? 1.0 - point.y : point.y;
    point.x = (rLeft == 1.0) ? 1.0 - point.x : point.x;

    vec4 bcolor = texture(bkg, vec2(point.x / 2.0 + ((rLeft == 1.0) ? 0.0 : 0.5), point.y));
    vec4 mcolor = texture(mask, vec2(point.x / 2.0 + ((rLeft == 1.0) ? 0.0 : 0.5), point.y));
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
    if (rLeft == 1.0) {
        if (point.x >= 1.0 - shadingWidth) {
            vec4 scolor = texture(lShading,
                                  vec2((point.x - (1.0 - shadingWidth)) / shadingWidth, point.y));
            color = mixAlphaChannels(color, scolor);
        }
    } else {
        if (point.x <= shadingWidth) {
            vec4 scolor = texture(rShading, vec2((point.x) / shadingWidth, point.y));
            color = mixAlphaChannels(color, scolor);
        }
    }

    color = color * mcolor.a; // apply mask
    color = mixAlphaChannels(bcolor, color); // apply background

    fragColor = color;
}
