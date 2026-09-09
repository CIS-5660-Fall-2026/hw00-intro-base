#version 300 es

precision highp float;

uniform vec4  u_Color;      
uniform float u_Time;      
uniform float u_NoiseScale; 

in vec4 fs_Pos;           
in vec4 fs_Nor;
in vec4 fs_LightVec;

out vec4 out_Col;

const int FBM_OCTAVES = 4;

// Hash a lattice point into a pseudo-random vector in [0, 1]^3.
vec3 random3(vec3 p) {
    return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 74.7)),
                          dot(p, vec3(269.5, 183.3, 246.1)),
                          dot(p, vec3(113.5, 271.9, 124.6))))
                 * 43758.5453);
}

// The contribution of a single lattice corner to the noise value at p.
float surflet(vec3 p, vec3 gridPoint) {
    vec3 t2 = abs(p - gridPoint);

    // Quintic falloff 1 - 6t^5 + 15t^4 - 10t^3, evaluated per axis. 
    vec3 t = vec3(1.0) - 6.0 * pow(t2, vec3(5.0))
                       + 15.0 * pow(t2, vec3(4.0))
                       - 10.0 * pow(t2, vec3(3.0));

    // Random gradient at this corner, remapped from [0, 1] to [-1, 1]
    vec3 gradient = random3(gridPoint) * 2.0 - vec3(1.0);
    vec3 diff = p - gridPoint;

    return dot(diff, gradient) * t.x * t.y * t.z;
}

// 3D Perlin noise: sum the surflets of the 8 corners of the unit cell that
// contains p. In 3D that is 2^3 corners, versus the 4 of the 2D version.
float perlin3D(vec3 p) {
    float sum = 0.0;
    for (int dx = 0; dx <= 1; ++dx) {
        for (int dy = 0; dy <= 1; ++dy) {
            for (int dz = 0; dz <= 1; ++dz) {
                sum += surflet(p, floor(p) + vec3(dx, dy, dz));
            }
        }
    }
    return sum;
}

// Fractal Brownian motion: stack octaves of Perlin noise, each at twice the
// frequency and half the amplitude of the one before. This is what turns a
// single smooth blobby field into something with detail at every scale.
float fbm(vec3 p) {
    float sum = 0.0;
    float amp = 0.5;
    float freq = 1.0;
    for (int i = 0; i < FBM_OCTAVES; ++i) {
        sum += perlin3D(p * freq) * amp;
        freq *= 2.0;
        amp *= 0.5;
    }
    return sum;
}

void main()
{
    // Object-space position is the 3D noise input. u_NoiseScale controls how
    // many noise cells span the object.
    vec3 p = fs_Pos.xyz * u_NoiseScale;

    // u_Time is a raw frame counter, so scale it down to a slow drift.
    float t = u_Time * 0.005;

    // --- Domain warping ---------------------------------------------------
    // Sample a vector of noise and use it to displace the point at which the
    // main FBM is evaluated.
    vec3 warp = vec3(perlin3D(p + vec3(0.0, 0.0, t)),
                     perlin3D(p + vec3(5.2, 1.3, t)),
                     perlin3D(p + vec3(1.7, 9.2, t)));

    float n = fbm(p + 1.5 * warp);

    n = clamp(n * 2.0 + 0.5, 0.0, 1.0);

    // --- Color ramp -------------------------------------------------------
    vec3 base = u_Color.rgb;
    vec3 deep = base * 0.25;
    vec3 hot  = mix(base, vec3(1.0, 0.95, 0.8), 0.85);

    vec3 albedo = mix(deep, base, smoothstep(0.20, 0.60, n));
    albedo = mix(albedo, hot, smoothstep(0.70, 0.95, n));

    float vein = 1.0 - smoothstep(0.0, 0.05, abs(n - 0.5));

    // --- Lambert shading --------------------------------------------------
    float diffuseTerm = clamp(dot(normalize(fs_Nor), normalize(fs_LightVec)), 0.0, 1.0);
    float ambientTerm = 0.25;
    float lightIntensity = diffuseTerm + ambientTerm;

    out_Col = vec4(albedo * lightIntensity + hot * vein * 0.5, u_Color.a);
}
