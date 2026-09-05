#version 300 es

precision highp float;

uniform vec4 u_Color; // The color with which to render this instance of geometry.

// These are the interpolated values out of the rasterizer, so you can't know
// their specific values without knowing the vertices that contributed to them
in vec3 fs_Pos;
in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec4 fs_Col;
in vec2 fs_UV;

out vec4 out_Col; // This is the final output color that you will see on your
                  // screen for the pixel that is currently being processed.

// returns random gradient vector
vec3 randomGradient3(vec3 p) 
{
    // hash p into pseudorandom angle
    p = p + 0.02;
    float x = dot(p, vec3(123.4, 234.5, 345.6));
    float y = dot(p, vec3(234.5, 345.6, 456.7));
    float z = dot(p, vec3(345.6, 456.7, 567.8));
    vec3 grad = vec3(x, y, z);
    grad = sin(grad) * 43758.5453;
    return normalize(sin(grad));
}


// easing function used by improved perlin noise
float ease(float t)
{
    return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

// perlin noise function
float perlin(vec3 p)
{
    // 1. get local position in unit cube
    vec3 pi = floor(p); // get integer coords of bottom-left corner of unit cube
    vec3 pf = p - pi; // get fractional (position) within unit cell

    // 2. get corner positions using pi (bottom-left)
    vec3 c000 = pi + vec3(0.0, 0.0, 0.0);
    vec3 c100 = pi + vec3(1.0, 0.0, 0.0);
    vec3 c010 = pi + vec3(0.0, 1.0, 0.0);
    vec3 c110 = pi + vec3(1.0, 1.0, 0.0);
    vec3 c001 = pi + vec3(0.0, 0.0, 1.0);
    vec3 c101 = pi + vec3(1.0, 0.0, 1.0);
    vec3 c011 = pi + vec3(0.0, 1.0, 1.0);
    vec3 c111 = pi + vec3(1.0, 1.0, 1.0);

    // 3. calculate distance vectors + dot products against gradient vectors
    float d000 = dot(randomGradient3(c000), pf - vec3(0.0, 0.0, 0.0));
    float d100 = dot(randomGradient3(c100), pf - vec3(1.0, 0.0, 0.0));
    float d010 = dot(randomGradient3(c010), pf - vec3(0.0, 1.0, 0.0));
    float d110 = dot(randomGradient3(c110), pf - vec3(1.0, 1.0, 0.0));
    float d001 = dot(randomGradient3(c001), pf - vec3(0.0, 0.0, 1.0));
    float d101 = dot(randomGradient3(c101), pf - vec3(1.0, 0.0, 1.0));
    float d011 = dot(randomGradient3(c011), pf - vec3(0.0, 1.0, 1.0));
    float d111 = dot(randomGradient3(c111), pf - vec3(1.0, 1.0, 1.0));

    // 4. interpolate between values (trilinear)
    vec3 f = vec3(ease(pf.x), ease(pf.y), ease(pf.z));

    // mix between 4 edges
    float x00 = mix(d000, d100, f.x);
    float x10 = mix(d010, d110, f.x);
    float x01 = mix(d001, d101, f.x);
    float x11 = mix(d011, d111, f.x);

    // mix along 2 faces
    float y0 = mix(x00, x10, f.y);
    float y1 = mix(x01, x11, f.y);

    return mix(y0, y1, f.z);
}

void main()
{
    // lambertian calculation
    vec4 diffuseColor = u_Color;
    float diffuseTerm = dot(normalize(fs_Nor), normalize(fs_LightVec));
    diffuseTerm = clamp(diffuseTerm, 0.0, 1.0);
    float ambientTerm = 0.2;
    float lightIntensity = diffuseTerm + ambientTerm;

    // perlin calculation
    float zoom = 5.0;
    float n = perlin(fs_Pos * zoom) * 0.5 + 0.5;

    // blend colors
    vec3 baseColor = diffuseColor.rgb;
    vec3 noiseColor = vec3(n);
    vec3 surface = mix(baseColor, noiseColor, 0.5);
    out_Col = vec4(surface * lightIntensity, diffuseColor.a);
}
