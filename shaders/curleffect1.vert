#version 440

layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;

layout(location = 0) out vec2 qt_TexCoord0;
layout(location = 1) out float dist;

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

const float PI = 3.1415926;

void main() {
    qt_TexCoord0 = qt_MultiTexCoord0;
    gl_Position = qt_Matrix * qt_Vertex;

    float x = posX;
    // How much is lost in the curve?
    // 2 * PI * curlRadius = circumference
    float dc = curlRadius * PI * 0.5;

    x = x + dc * ((rLeft == 1.0) ? 1.0 : -1.0);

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
    float xx = (rLeft == 1.0) ? -x : 1.0 - x;
    float yy = 0.5 * ((rTop == 1.0) ? y - 0.5 : 0.5 - (1.0 - y));

    vec2 n = vec2(xx,yy);

    n = normalize(vec2(n.x, n.y));

    vec4 position = qt_Vertex;
    position.x /= rwidth;
    position.y /= rheight;

    position.y = (rTop == 1.0) ? 1.0 - position.y : position.y;
    position.x = (rLeft == 1.0) ? 1.0 - position.x : position.x;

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
    v.x *= rwidth;
    v.y *= rheight;

    // Position the vertex.
    gl_Position = qt_Matrix * v;
}
