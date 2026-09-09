#version 300 es

// Vertex shader for the custom Perlin noise material.
//
// Requirement 5: passes the object-space vertex position through to the
//                fragment shader as the 3D input to its noise function.
// Requirement 6: displaces the vertex positions with trigonometric functions of
//                position and time, so the cube writhes as it renders.

uniform mat4 u_Model;       // Transformation of the object we're rendering
uniform mat4 u_ModelInvTr;  // Inverse transpose of the model matrix, for normals
uniform mat4 u_ViewProj;    // The camera's transformation
uniform float u_Time;       // Incrementing tick counter from main.ts
uniform float u_Amplitude;  // Strength of the sine ripple
uniform float u_Twist;      // Strength of the twist about the Y axis

in vec4 vs_Pos;
in vec4 vs_Nor;

out vec4 fs_Pos;            // Object-space position: the 3D input to the noise
out vec4 fs_Nor;
out vec4 fs_LightVec;

const vec4 lightPos = vec4(5, 5, 3, 1);

// Displace a point using trigonometric functions of its own position and time.
vec3 deform(vec3 p, float t) {
    // Twist about the Y axis by an angle that varies with height and with time.
    // A rotation is rigid, so this bends the cube without inflating it.
    float angle = u_Twist * sin(1.5 * p.y + 0.8 * t);
    float s = sin(angle);
    float c = cos(angle);
    p = vec3(c * p.x - s * p.z,
             p.y,
             s * p.x + c * p.z);

    p += u_Amplitude * vec3(sin(2.3 * p.y + 1.7 * t),
                            sin(2.9 * p.z + 1.3 * t),
                            sin(3.1 * p.x + 1.1 * t));

    return p;
}

void main()
{
    fs_Pos = vs_Pos;

    float t = u_Time * 0.01;
    vec3 displaced = deform(vs_Pos.xyz, t);

    // Recompute the normal to match the deformed surface.
    vec3 n = normalize(vs_Nor.xyz);

    // Any vector not parallel to n seeds the tangent basis; swap the seed near
    // the poles so the cross product never degenerates to zero.
    vec3 seed = abs(n.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
    vec3 tangent = normalize(cross(seed, n));
    vec3 bitangent = cross(n, tangent);   // chosen so cross(tangent, bitangent) == n

    float eps = 0.01;
    vec3 dt = deform(vs_Pos.xyz + eps * tangent, t) - displaced;
    vec3 db = deform(vs_Pos.xyz + eps * bitangent, t) - displaced;
    vec3 deformedNor = normalize(cross(dt, db));

    mat3 invTranspose = mat3(u_ModelInvTr);
    fs_Nor = vec4(invTranspose * deformedNor, 0);

    // Lighting and clip position both use the displaced point, so the light
    // responds to where the surface actually ended up.
    vec4 modelposition = u_Model * vec4(displaced, 1.0);
    fs_LightVec = lightPos - modelposition;

    gl_Position = u_ViewProj * modelposition;
}
