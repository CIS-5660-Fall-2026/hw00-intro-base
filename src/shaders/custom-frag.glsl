#version 300 es
precision highp float;
uniform float u_Time;
uniform vec4 u_Color;

in vec3 fs_Pos;
in vec3 fs_Nor;
in vec4 fs_Col;
in float fs_Ripple;
layout(location = 0) out vec4 out_Color;

vec3 random3(vec3 p) {
    return fract(sin(vec3(
        dot(p, vec3(127.1, 311.7, 74.7)),
        dot(p, vec3(269.5, 183.3, 246.1)),
        dot(p, vec3(113.5, 271.9, 124.6))
    )) * 43758.5453);
}

float surflet(vec3 p, vec3 gridPoint) {
    // Compute the distance between p and the grid point along each axis, and warp it with a
    // quintic function so we can smooth our cells
    vec3 t2 = abs(p - gridPoint);
    vec3 t = vec3(1.0) - 6.0 * t2*t2*t2*t2*t2 + 15.0 * t2*t2*t2*t2 - 10.0 * t2*t2*t2;
    // Get the random vector for the grid point (assume we wrote a function random2
    // that returns a vec2 in the range [0, 1])
    vec3 gradient = random3(gridPoint) * 2. - vec3(1.0, 1.0, 1.0);
    // Get the vector from the grid point to P
    vec3 diff = p - gridPoint;
    // Get the value of our height field by dotting grid->P with our gradient
    float height = dot(diff, gradient);
    // Scale our height field (i.e. reduce it) by our polynomial falloff function
    return height * t.x * t.y * t.z;
}

float perlinNoise3D(vec3 p) {
        float surfletSum = 0.0;
        for(int dx = 0; dx <= 1; ++dx) {
                for(int dy = 0; dy <= 1; ++dy) {
                        for(int dz = 0; dz <= 1; ++dz) {
                                surfletSum += surflet(p, floor(p) + vec3(dx, dy, dz));
                        }
                }
        }
        return surfletSum;
}

void main() {
    vec3 baseColor = u_Color.rgb;

    vec3 noisePosition = fs_Pos * 2.0 + vec3(0.0, 0.0, u_Time * 0.2);
    float noise = perlinNoise3D(noisePosition);

    float noise01 = clamp(noise * 0.5 + 0.5, 0.0, 1.0);

    float dist = length(fs_Pos.xy);

    float ripple = sin(dist * 18.0 - u_Time * 3.0 + noise * 6.0);

    ripple = 0.5 + 0.5 * ripple;

    ripple = smoothstep(0.4, 0.9, ripple);

    vec3 Col1 = baseColor * 0.2;
    vec3 Col2 = baseColor * 1.3;
    vec3 Col3 = vec3(1.0, 0.7, 1.0);

    vec3 finalColor = mix(Col1, Col2, noise01);
    finalColor += Col3 * ripple * 0.35;

    out_Color = vec4(clamp(finalColor, 0.0, 1.0), 1.0);
}
