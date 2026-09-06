#version 300 es

// Custom vertex shader for the Cube: on top of the standard MVP transform,
// this non-uniformly displaces each vertex along the model's local axes
// using trig functions of the vertex's own position and an incrementing
// time uniform, producing a wobbling animation.

uniform mat4 u_Model;
uniform mat4 u_ModelInvTr;
uniform mat4 u_ViewProj;
uniform float u_Time;

in vec4 vs_Pos;
in vec4 vs_Nor;
in vec4 vs_Col;

out vec4 fs_Nor;
out vec4 fs_LightVec;
out vec4 fs_Col;
out vec4 fs_Pos; // Local-space position, forwarded for use as a 3D noise domain in the fragment shader

const vec4 lightPos = vec4(5, 5, 3, 1);

void main()
{
    fs_Col = vs_Col;
    fs_Pos = vs_Pos;

    mat3 invTranspose = mat3(u_ModelInvTr);
    fs_Nor = vec4(invTranspose * vec3(vs_Nor), 0);

    vec4 pos = vs_Pos;

    // Each axis is driven by a different trig function/frequency/phase so
    // the displacement is non-uniform rather than a single uniform pulse.
    // Low frequency + slow time speed + small amplitude reads as a gentle
    // breathing pulse rather than an obvious wobble. All three stay in the
    // sin/cos family (rather than tan) so the motion has no discontinuities.
    float dispX = sin(pos.y * 1.5 + u_Time * 0.015) * 0.06;
    float dispY = cos(pos.z * 1.5 + u_Time * 0.015) * 0.06;
    float dispZ = sin(pos.x * 1.2 + u_Time * 0.02 + 1.57) * 0.04;

    pos.x += dispX;
    pos.y += dispY;
    pos.z += dispZ;

    vec4 modelposition = u_Model * pos;

    fs_LightVec = lightPos - modelposition;

    gl_Position = u_ViewProj * modelposition;
}
