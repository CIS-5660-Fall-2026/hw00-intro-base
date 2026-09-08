#version 300 es

// This is a fragment shader. If you've opened this file first, please
// open and read lambert.vert.glsl before reading on.
// Unlike the vertex shader, the fragment shader actually does compute
// the shading of geometry. For every pixel in your program's output
// screen, the fragment shader is run for every bit of geometry that
// particular pixel overlaps. By implicitly interpolating the position
// data passed into the fragment shader by the vertex shader, the fragment shader
// can compute what color to apply to its pixel based on things like vertex
// position, light position, and vertex color.
precision highp float;

uniform vec4 u_Color; // The color with which to render this instance of geometry.

uniform float u_Time;  

// These are the interpolated values out of the rasterizer, so you can't know
// their specific values without knowing the vertices that contributed to them
in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec4 fs_Col;
in vec4 fs_Pos;
in float fs_bounce;

out vec4 out_Col; // This is the final output color that you will see on your
                  // screen for the pixel that is currently being processed.

float quintic(float t) {
    return t * t * t * (t * (t * 6.f - 15.f) + 10.f);
}

vec3 quintic(vec3 xyz) {
    return vec3(quintic(xyz.x),
                quintic(xyz.y),
                quintic(xyz.z));
}

vec3 random3Dto3D(vec3 xyz) {
    vec3 sins = sin(vec3(dot(xyz, vec3(127.1f, 311.7f, 531.8f)),
                         dot(xyz, vec3(269.5f, 183.3f, 121.3f)),
                         dot(xyz, vec3(420.6f, 631.2f, 302.9f))));
    sins *= 43758.54f;
    return fract(sins);
}

float perlinNoise3D(vec3 uvw) {
    float surfletSum = 0.f;
    // Iterate over the eight corners around uvw
    for (int dx = 0; dx <= 1; ++dx) {
        for (int dy = 0; dy <= 1; ++dy) {
            for (int dz = 0; dz <= 1; ++dz) {
                vec3 gridPoint = floor(uvw) + vec3(dx, dy, dz);

                // Compute falloff function
                vec3 dist = abs(uvw - gridPoint);
                vec3 t = vec3(1.f) - quintic(dist);

                // Get random vector for the grid point
                vec3 gradient = 2.f * random3Dto3D(gridPoint) - vec3(1.f);

                // Get vector from grid point to uvw
                vec3 diff = uvw - gridPoint;

                // Get value of height field by dotting diff w/ gradient
                float height = dot(diff, gradient);

                // Scale height field by polynomial fallof func
                surfletSum += height * t.x * t.z * t.y;
            }
        }
    }
    return surfletSum;
}

float fbm3D(vec3 uvw) {
    float total = 0.f;
    float freq = 2.f;
    float amp = 0.5f;
    float persistence = 0.5f;
    const int octaves = 3;

    for (int i = 0; i < octaves; ++i) {
        total += perlinNoise3D(uvw * freq) * amp;

        freq *= 2.f;
        amp *= persistence;
    }
    return total;
}


void main()
{
    // Material base color (before shading)
        vec4 diffuseColor = u_Color;

        // Normalize bounce amt to 0-1
        float bounce = fs_bounce * 0.5f;

        // Vary color w/ bounce
        vec4 color = u_Color;
        color.rgb = u_Color.rgb * (vec3(bounce) * 0.8f + 0.2f);

        // Create noise mask
        float noise = fbm3D(fs_Pos.xyz);
        noise = noise * 0.5 + 0.5; // -1,1 -> 0,1
        float t = smoothstep(0.45, 0.7, noise);
        diffuseColor = mix(color, color * 0.5f, t);

        // Calculate the diffuse term for Lambert shading
        float diffuseTerm = dot(normalize(fs_Nor), normalize(fs_LightVec));
        // Avoid negative lighting values
        // diffuseTerm = clamp(diffuseTerm, 0, 1);

        float ambientTerm = 0.2;

        float lightIntensity = diffuseTerm + ambientTerm;   //Add a small float value to the color multiplier
                                                            //to simulate ambient lighting. This ensures that faces that are not
                                                            //lit by our point light are not completely black.

        // Compute final shaded color
        out_Col = vec4(diffuseColor.rgb * lightIntensity, diffuseColor.a);
}
