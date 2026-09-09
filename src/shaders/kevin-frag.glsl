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

uniform vec4 u_EnvColor; // the color of the environment

uniform vec4 u_CamPos; // the position of the camera

// These are the interpolated values out of the rasterizer, so you can't know
// their specific values without knowing the vertices that contributed to them
in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec4 fs_Col;
in vec4 fs_Pos;
in vec4 fs_LocalPos;
uniform mat4 u_ModelInvTr;
out vec4 out_Col; // This is the final output color that you will see on your
                  // screen for the pixel that is currently being processed.

float random(float x) {
    float f = 43758.5453123f;
    return fract(sin(x) * f);
}

float random(vec2 st) {
    return random(st.x + st.y * 57.0f);
}

float random(vec3 st) {
    return random(st.x + st.y * 57.0f + st.z * 123.0f);
}

vec3 randomOnUnitSphere(vec3 seed) {
    float u = random(seed);
    float v = random(seed + 17.23f);

    float z = 1.0f - 2.0f * u;
    float r = sqrt(1.0f - z * z);
    float phi = 2.0f * 3.14159265359f * v;

    return vec3(r * cos(phi), r * sin(phi), z);
}

float perlinNoise(vec3 p) {

    // implement perlin noise here
    vec3 cell = vec3(floor(p));

    vec3 f = fract(p); // local coordinates within the cell

    vec3 p000 = randomOnUnitSphere(cell + vec3(0, 0, 0));
    vec3 p100 = randomOnUnitSphere(cell + vec3(1, 0, 0));
    vec3 p010 = randomOnUnitSphere(cell + vec3(0, 1, 0));
    vec3 p110 = randomOnUnitSphere(cell + vec3(1, 1, 0));

    vec3 p001 = randomOnUnitSphere(cell + vec3(0, 0, 1));
    vec3 p101 = randomOnUnitSphere(cell + vec3(1, 0, 1));
    vec3 p011 = randomOnUnitSphere(cell + vec3(0, 1, 1));
    vec3 p111 = randomOnUnitSphere(cell + vec3(1, 1, 1));

    float d000 = dot(p000, f - vec3(0, 0, 0));
    float d100 = dot(p100, f - vec3(1, 0, 0));
    float d010 = dot(p010, f - vec3(0, 1, 0));
    float d110 = dot(p110, f - vec3(1, 1, 0));
    float d001 = dot(p001, f - vec3(0, 0, 1));
    float d101 = dot(p101, f - vec3(1, 0, 1));
    float d011 = dot(p011, f - vec3(0, 1, 1));
    float d111 = dot(p111, f - vec3(1, 1, 1));

    vec3 fade = smoothstep(0.0f, 1.0f, f);

    float nx00 = mix(d000, d100, fade.x);
    float nx10 = mix(d010, d110, fade.x);

    float nx01 = mix(d001, d101, fade.x);
    float nx11 = mix(d011, d111, fade.x);

    float nxy0 = mix(nx00, nx10, fade.y);
    float nxy1 = mix(nx01, nx11, fade.y);

    float nxyz = mix(nxy0, nxy1, fade.z);

    return nxyz;
}

float fbm(vec3 x, int octaves, float amplitude, float frequency, vec3 shift, float lacunarity, float gain) {
    float value = 0.0f;
    for(int i = 0; i < octaves; ++i) {
        float sn = perlinNoise(x * frequency);
        value += amplitude * sn;
        x += shift;
        frequency *= lacunarity;
        amplitude *= gain;
    }
    return value;
}

float worleyNoise(vec3 x) {
    // Placeholder for Worley noise implementation
    // You can implement the actual Worley noise function here
    return 0.0f; // Return a dummy value for now
}

float getVolume(vec3 pos) {

    int octaves = 5;
    float amplitude = 0.5f;
    float frequency = 3.0f;
    vec3 shift = vec3(0.0f, 0.0f, 0.0f);
    float lacunarity = 2.0f;
    float gain = 0.5f;

    float noiseValue = fbm(pos, octaves, amplitude, frequency, shift, lacunarity, gain);

    noiseValue = noiseValue + 0.2f;

    return clamp(noiseValue, 0.0f, 1.0f);
}

bool isWithinBounds(vec3 pos, vec3 bounds) {
    return all(greaterThanEqual(pos, -bounds)) && all(lessThanEqual(pos, bounds));
}

void main() {
    float diffuseTerm = clamp(dot(normalize(fs_Nor), normalize(fs_LightVec)), 0.0f, 1.0f);
    float ambientTerm = 0.2f;
    float lightIntensity = diffuseTerm + ambientTerm;

    mat4 modelInv = transpose(u_ModelInvTr);
    vec3 localCamPos = (modelInv * u_CamPos).xyz;
    vec3 localLightDir = normalize((modelInv * vec4(fs_LightVec.xyz, 0.0f)).xyz);

    vec3 bounds = vec3(2.0f);
    float stepSize = 0.1f; 

    // MARCH IN LOCAL SPACE
    vec3 rayPos = fs_LocalPos.xyz;
    vec3 rayDir = normalize(fs_LocalPos.xyz - localCamPos);

    rayPos += rayDir * (stepSize * 0.5f);

    vec3 accumulatedColor = vec3(0.0f);
    float transmission = 1.0f;

    for(int i = 0; i < 30; ++i) {
        if(!isWithinBounds(rayPos, bounds)) {
            break;
        }

        float density = getVolume(rayPos);

        if(density > 0.01f) {
            float opacity = density * 0.15f;

            vec3 lightRayPos = rayPos;
            float lightTransmission = 1.0f;

            for(int j = 0; j < 6; ++j) {
                lightRayPos += localLightDir * stepSize;
                float lightDensity = getVolume(lightRayPos);
                lightTransmission *= (1.0f - (lightDensity * 0.15f));
            }

            float shadowTerm = 0.3f + (0.7f * lightTransmission);

            accumulatedColor += transmission * opacity * shadowTerm * u_Color.rgb;
            transmission *= (1.0f - opacity);

            if(transmission < 0.01f)
                break;
        }

        rayPos += rayDir * stepSize;
    }

    vec3 finalColor = accumulatedColor + (u_EnvColor.rgb * transmission);
    out_Col = vec4(finalColor, 1.0f);
}