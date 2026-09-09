#version 300 es

precision highp float;

uniform vec4 u_Color;
uniform float u_Time;

in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec3 fs_Pos;

out vec4 out_Col;

float random3D(vec3 p)
{
    return fract(
        sin(dot(p, vec3(127.1, 311.7, 74.7)))
        * 43758.5453123
    );
}

float noise3D(vec3 p)
{
    vec3 cell = floor(p);
    vec3 localPosition = fract(p);

    vec3 smoothPosition =
        localPosition * localPosition *
        (3.0 - 2.0 * localPosition);

    float n000 = random3D(cell + vec3(0.0, 0.0, 0.0));
    float n100 = random3D(cell + vec3(1.0, 0.0, 0.0));
    float n010 = random3D(cell + vec3(0.0, 1.0, 0.0));
    float n110 = random3D(cell + vec3(1.0, 1.0, 0.0));
    float n001 = random3D(cell + vec3(0.0, 0.0, 1.0));
    float n101 = random3D(cell + vec3(1.0, 0.0, 1.0));
    float n011 = random3D(cell + vec3(0.0, 1.0, 1.0));
    float n111 = random3D(cell + vec3(1.0, 1.0, 1.0));

    float x00 = mix(n000, n100, smoothPosition.x);
    float x10 = mix(n010, n110, smoothPosition.x);
    float x01 = mix(n001, n101, smoothPosition.x);
    float x11 = mix(n011, n111, smoothPosition.x);

    float y0 = mix(x00, x10, smoothPosition.y);
    float y1 = mix(x01, x11, smoothPosition.y);

    return mix(y0, y1, smoothPosition.z);
}

float fbm(vec3 p)
{
    float value = 0.0;
    float amplitude = 0.5;

    mat3 transform = mat3(
         0.00,  0.80,  0.60,
        -0.80,  0.36, -0.48,
        -0.60, -0.48,  0.64
    );

    for (int i = 0; i < 6; ++i)
    {
        value += amplitude * noise3D(p);

        p = transform * p * 2.03;
        amplitude *= 0.5;
    }

    return value;
}

// wrap fbm to create lava patterns
float warpedFBM(vec3 p)
{
    // flow with time
    float time = u_Time * 0.25;

    // warp1
    vec3 warp1 = vec3(
        fbm(p + vec3(0.0, time, 0.0)),
        fbm(p + vec3(5.2, 1.3, time)),
        fbm(p + vec3(1.7, 9.2, -time))
    );

    // warp2
    vec3 warp2 = vec3(
        fbm(p + 2.0 * warp1 + vec3(1.7, 9.2, time)),
        fbm(p + 2.0 * warp1 + vec3(8.3, 2.8, -time)),
        fbm(p + 2.0 * warp1 + vec3(3.4, 4.1, time))
    );

    return fbm(p + 3.0 * warp2);
}

void main()
{
    vec3 noisePosition = fs_Pos * 2.2;
    float pattern = warpedFBM(noisePosition);

    float cracks = smoothstep(0.35, 0.75, pattern);
    float hotCore = smoothstep(0.65, 0.9, pattern);

    vec3 darkRock = vec3(0.015, 0.01, 0.025);
    vec3 mainColor = u_Color.rgb;
    vec3 hotColor = mix(
        mainColor,
        vec3(1.0, 0.9, 0.35),
        0.75
    );

    vec3 proceduralColor = mix(
        darkRock,
        mainColor,
        cracks
    );

    proceduralColor = mix(
        proceduralColor,
        hotColor,
        hotCore
    );

    // lambert lighting
    vec3 normal = normalize(fs_Nor.xyz);
    vec3 lightDirection = normalize(fs_LightVec.xyz);

    float diffuse = max(
        dot(normal, lightDirection),
        0.0
    );

    float lighting = 0.25 + 0.75 * diffuse;

    // bright regions
    vec3 emissive = hotColor * hotCore * 0.65;

    vec3 finalColor = proceduralColor * lighting + emissive;

    finalColor = finalColor / (finalColor + vec3(1.0));

    out_Col = vec4(finalColor, u_Color.a);
}