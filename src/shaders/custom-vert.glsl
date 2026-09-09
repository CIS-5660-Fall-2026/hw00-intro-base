#version 300 es
precision highp float;

uniform mat4 u_Model;
uniform mat4 u_ModelInvTr;
uniform mat4 u_ViewProj;
uniform float u_Time;

in vec3 vs_Pos;
in vec3 vs_Nor;
in vec4 vs_Col;

out vec3 fs_Pos;
out vec3 fs_Nor;
out vec4 fs_Col;

void main() {
    vec3 pos = vs_Pos;

    pos.y += 0.25 * sin(u_Time * 2.0 + vs_Pos.x * 3.0 + vs_Pos.z * 3.0);

    fs_Pos = pos;
    fs_Nor = normalize(mat3(u_ModelInvTr) * vs_Nor);
    fs_Col = vs_Col;

    gl_Position = u_ViewProj * u_Model * vec4(pos, 1.0);
}