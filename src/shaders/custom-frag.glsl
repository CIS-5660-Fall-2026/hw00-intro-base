#version 300 es

// Custom fragment shader for the Cube. Functionally identical to lambert-frag.glsl
// for now — this file will grow 3D FBM noise in a later step.

precision highp float;

uniform vec4 u_Color;

in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec4 fs_Col;
in vec4 fs_Pos;

out vec4 out_Col;

// Pseudo-random hash from a 3D point to a float in [0, 1)
float random3D(vec3 p) {
    return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453123);
}

// Trilinearly-interpolated 3D value noise in [0, 1)
float noise3D(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f); // smoothstep easing for the interpolation

    float n000 = random3D(i + vec3(0.0, 0.0, 0.0));
    float n100 = random3D(i + vec3(1.0, 0.0, 0.0));
    float n010 = random3D(i + vec3(0.0, 1.0, 0.0));
    float n110 = random3D(i + vec3(1.0, 1.0, 0.0));
    float n001 = random3D(i + vec3(0.0, 0.0, 1.0));
    float n101 = random3D(i + vec3(1.0, 0.0, 1.0));
    float n011 = random3D(i + vec3(0.0, 1.0, 1.0));
    float n111 = random3D(i + vec3(1.0, 1.0, 1.0));

    float nx00 = mix(n000, n100, f.x);
    float nx10 = mix(n010, n110, f.x);
    float nx01 = mix(n001, n101, f.x);
    float nx11 = mix(n011, n111, f.x);

    float nxy0 = mix(nx00, nx10, f.y);
    float nxy1 = mix(nx01, nx11, f.y);

    return mix(nxy0, nxy1, f.z);
}

// Fractal Brownian Motion: sum multiple octaves of noise at increasing
// frequency and decreasing amplitude for a more organic, detailed pattern.
float fbm3D(vec3 p) {
    float total = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;
    for (int i = 0; i < 5; i++) {
        total += noise3D(p * frequency) * amplitude;
        frequency *= 2.0;
        amplitude *= 0.5;
    }
    return total;
}

void main()
{
    vec4 diffuseColor = u_Color;

    float n = fbm3D(fs_Pos.xyz * 1.5);
    // Modulate brightness between a darker and brighter version of the base
    // color using the noise value, producing a marbled look.
    diffuseColor.rgb = mix(diffuseColor.rgb * 0.35, diffuseColor.rgb * 1.4, n);

    float diffuseTerm = dot(normalize(fs_Nor), normalize(fs_LightVec));
    float ambientTerm = 0.2;
    float lightIntensity = diffuseTerm + ambientTerm;

    out_Col = vec4(diffuseColor.rgb * lightIntensity, diffuseColor.a);
}
