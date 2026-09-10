#version 300 es

precision highp float;

uniform vec4 u_Color;

in vec4 fs_Nor;
in vec4 fs_LightVec;
in vec4 fs_Col;
in vec3 fs_Pos;

out vec4 out_Col;

// This function is authored by IQ (https://www.shadertoy.com/view/Xsl3Dl)
vec3 hash( vec3 p )
{
	p = vec3( dot(p,vec3(127.1,311.7, 74.7)),
			  dot(p,vec3(269.5,183.3,246.1)),
			  dot(p,vec3(113.5,271.9,124.6)));

	return -1.0 + 2.0*fract(sin(p)*43758.5453123);
}

// 3D Perlin noise
float perlinNoise(vec3 p)
{
    vec3 cell = floor(p);
    vec3 local = fract(p);
    vec3 fade = local * local * local * (local * (local * 6.0 - 15.0) + 10.0); // perlin's quintic fade

    vec3 g000 = normalize(hash(cell + vec3(0, 0, 0)) * 2.0 - 1.0);
    vec3 g100 = normalize(hash(cell + vec3(1, 0, 0)) * 2.0 - 1.0);
    vec3 g010 = normalize(hash(cell + vec3(0, 1, 0)) * 2.0 - 1.0);
    vec3 g110 = normalize(hash(cell + vec3(1, 1, 0)) * 2.0 - 1.0);
    vec3 g001 = normalize(hash(cell + vec3(0, 0, 1)) * 2.0 - 1.0);
    vec3 g101 = normalize(hash(cell + vec3(1, 0, 1)) * 2.0 - 1.0);
    vec3 g011 = normalize(hash(cell + vec3(0, 1, 1)) * 2.0 - 1.0);
    vec3 g111 = normalize(hash(cell + vec3(1, 1, 1)) * 2.0 - 1.0);

    float n000 = dot(g000, local - vec3(0, 0, 0));
    float n100 = dot(g100, local - vec3(1, 0, 0));
    float n010 = dot(g010, local - vec3(0, 1, 0));
    float n110 = dot(g110, local - vec3(1, 1, 0));
    float n001 = dot(g001, local - vec3(0, 0, 1));
    float n101 = dot(g101, local - vec3(1, 0, 1));
    float n011 = dot(g011, local - vec3(0, 1, 1));
    float n111 = dot(g111, local - vec3(1, 1, 1));

    float z0 = mix(mix(n000, n100, fade.x), mix(n010, n110, fade.x), fade.y);
    float z1 = mix(mix(n001, n101, fade.x), mix(n011, n111, fade.x), fade.y);
    return mix(z0, z1, fade.z) * 0.5 + 0.5;
}

// 3D Worley noise (returns distance to closest seed)
float worleyNoise(vec3 p)
{
    vec3 cell = floor(p);
    vec3 local = fract(p);
    float closestDist = 10.0;

    for (int z = -1; z <= 1; ++z) {
        for (int y = -1; y <= 1; ++y) {
            for (int x = -1; x <= 1; ++x) {
                vec3 neighbor = vec3(float(x), float(y), float(z));
                vec3 seed = neighbor + hash(cell + neighbor);
                closestDist = min(closestDist, length(seed - local));
            }
        }
    }

    return closestDist;
}

void main()
{
    float distort = perlinNoise(fs_Pos * 1.0);  // 0.08
    vec3 distortPos = fs_Pos * 15.0 + vec3(distort * 180.0, distort * 140.0, distort * 190.0);  // fs_Pos * 35
    float worley = worleyNoise(distortPos * 1.0);  // 0.08

    float worleyColor = smoothstep(0.48, 0.72, worley);
    // float worleyColor = smoothstep(0.01, 0.72, worley);

    // dark = vec3(0.05, 0.03, 0.02);
    vec3 tint = mix(vec3(0.34, 0.22, 0.10), u_Color.rgb, 0.48);
    vec3 materialColor = mix(vec3(0.00, 0.00, 0.00), tint, 0.55 + 0.45 * distort);
    materialColor *= 1.0 - 0.72 * worleyColor;
    // materialColor *= 0.72 * worleyColor; evil color HOHO!

    float diffuse = max(dot(normalize(fs_Nor.xyz), normalize(fs_LightVec.xyz)), 0.0);
    float lightIntensity = 0.24 + 0.76 * diffuse; // ambient = 0.24
    out_Col = vec4(materialColor * lightIntensity, u_Color.a);
}

