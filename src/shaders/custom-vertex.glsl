#version 300 es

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
out vec3 fs_Pos;

const vec4 lightPos = vec4(5, 5, 3, 1);

void main()
{
    fs_Col = vs_Col;

    mat3 invTranspose = mat3(u_ModelInvTr);
    fs_Nor = vec4(invTranspose * vec3(vs_Nor), 0);

    // Animate cube
    vec3 animation = vec3(
        1.0 + 0.12 * sin(u_Time),
        1.0 + 0.08 * sin(u_Time * 1.2 + 2.0),
        1.0 + 0.10 * sin(u_Time * 0.9 + 4.0)
    );
    vec4 newPos = vec4(vs_Pos.xyz * animation, vs_Pos.w);

    vec4 modelposition = u_Model * newPos;
    fs_Pos = modelposition.xyz;

    fs_LightVec = lightPos - modelposition;

    gl_Position = u_ViewProj * modelposition;
}
