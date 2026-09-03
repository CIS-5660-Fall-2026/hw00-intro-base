#version 300 es

precision highp float;

in vec4 fs_Pos;

uniform vec4 u_Color;
uniform mat4 u_InverseViewProj;
uniform float u_Time;

const float u_Altitude = 400.0;

out vec4 outColor;

const vec3 base = vec3(60, 100, 181) / 255.0;
const vec3 ambient = vec3(148, 157, 161) / 255.0;

const vec3 nightBase = vec3(2, 7, 15) / 255.0;
const vec3 nightAmbient = vec3(3, 20, 42) / 255.0;

const vec3 sunset = vec3(255, 222, 130) / 255.0;
const vec3 sunsetEdge = vec3(245, 110, 37) / 255.0;
const vec3 sunsetPink = vec3(148, 129, 111) / 255.0;
const vec3 sunsetPre = vec3(191, 147, 153) / 255.0;
const vec3 sunsetPost = vec3(235, 40, 0) / 255.0;

const float density = 0.35;
const float intensity = 2.0;
const float horizonStrength = 0.5;
const float horizonPowerSky = 8.0;
const float horizonPowerSun = 1.5;
const float horizonPowerSharp = 4.0;
const float horizonOffset = -1.0;

const vec3 star1 = vec3(208, 228, 245) / 255.0;
const vec3 star2 = vec3(86, 143, 186) / 255.0;

const float PI = 3.14159265;

vec3 random3(vec3 p) {
    return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 191.999)),
                          dot(p, vec3(269.5, 183.3, 765.54)),
                          dot(p, vec3(420.69, 631.2, 109.21))))
                 * 43758.5453);
}

vec3 fastWorley3D(vec3 p)
{
    vec3 pointInt = floor(p);
    vec3 pointFract = fract(p);
    float minDist = 1.0;
    vec3 bestPoint = vec3(0.0);

    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                vec3 neighbor = vec3(float(x), float(y), float(z));
                vec3 point = random3(pointInt + neighbor);
                vec3 diff = neighbor + point - pointFract;
                float dist = length(diff);

                if (dist < minDist) {
                    minDist = dist;
                    bestPoint = pointInt + neighbor + point;
                    if (dist < 0.1) return bestPoint;
                }
            }
        }
    }
    return bestPoint;
}

void main()
{
    vec3 d = normalize(fs_Pos.xyz);

    float time = 0.9;

    float lightX = cos(2.0 * PI * time);
    float lightY = sin(2.0 * PI * time);
    float lightZ = 0.0;
    vec3 lightDir = vec3(lightX, lightY, lightZ);

    vec3 up = vec3(0, 1.0, 0.0);
    float vertical = clamp(dot(d, up), -1.0, 1.0);
    float exposure = exp2(vertical * 0.75 - 1.25);
    float baseGradient = exp(-(1.0 - pow(1.0 - max(vertical, 0.0), vertical)) / density);
    vec3 sky = base;
    sky *= baseGradient / (intensity * intensity);
    sky = sky / sqrt(sky * sky + 1.0) * exposure * (intensity * intensity);
    float sunMix = (vertical * 0.5 + 0.5) * clamp(1.0 - vertical, 0.0, 1.0) * pow(1.0 - vertical * 0.6, 3.0);
    float horizonMix = pow(1.0 - abs(vertical - horizonOffset), horizonPowerSky) * horizonStrength;
    float lightMix = (1.0 - (1.0 - sunMix) * (1.0 - horizonMix));
    vec3 lightSky = pow(ambient, vec3(3.0)) * baseGradient;
    sky = mix(sqrt(sky * (1.0 - lightMix)), sqrt(lightSky), lightMix);    
    sky *= sky * 5.0;

    float horizon = clamp(pow(1.0 - abs(vertical - horizonOffset), horizonPowerSun), 0.0, 1.0);
    float horizonSharp = clamp(pow(1.0 - abs(vertical - horizonOffset), horizonPowerSharp), 0.0, 1.0);
    float east = d.x * 0.5 + 0.5;
    float west = 1.0 - east;
    float zenith = d.y * 0.5 + 0.5;

    vec3 night = mix(nightBase, nightAmbient, 1.0 - zenith);
    vec3 space = night;
    night = mix(night, night * 2.0, horizonSharp);
    float dt = abs(time - 0.75);
    dt = min(dt, 1.0 - dt);
    float dayNight = 1.0 - (dt / 0.5);
    dayNight = smoothstep(0.0, 1.0, dayNight);
    sky = mix(sky, night, dayNight);    

    float w = 0.12;
    float a = exp(-pow(time - 0.0, 2.0) / (2.0 * w * w));
    float b = exp(-pow(time - 1.0, 2.0) / (2.0 * w * w));
    float sunriseAmount = max(a, b);
    float sunsetAmount = exp(-pow(time - 0.5, 2.0) / (2.0 * w * w));

    float horizontal = cos(2.0 * PI * time);
    float sunCardinal = mix(east, west, 0.5 - 0.5 * horizontal);
    vec3 sunHorizonDir = normalize(vec3(horizontal * 20.0, -0.5, 0.0));

    float sunT = 1.2 * smoothstep(0.0, 1.0, 0.3 * (1.0 + dot(d, sunHorizonDir)));
    sunT = mix(sunT, mix(sunT, 1.0, horizonSharp), clamp(abs(sunCardinal) + 0.1, 0.0, 1.0));
    sunT *= max(sunriseAmount, sunsetAmount);

    vec3 sunBlend = mix(sunsetEdge * (sunT + 1.0), sunset, pow(sunT, 2.0));
    vec3 sunSky = mix(sunsetPink, sunBlend, pow(sunT, 0.5));

    float sunPrePostBlend = pow(max(sunriseAmount, sunsetAmount), 3.0);
    if (time < 0.5) {
        sunSky = mix(sunsetPre, sunSky, sunPrePostBlend);
    } else {
        sunSky = mix(sunsetPost, sunSky, sunPrePostBlend);
    }

    float starScale = 15.0;
    float starMinSize = 0.001;
    float starMaxSize = 0.005;
    float twinkleSpeed = 5.0;

    vec3 fp = fastWorley3D(d * starScale);
    vec3 tanX = normalize(cross(up, fp));
    vec3 tanY = normalize(cross(fp, tanX));
    vec2 p = vec2(dot(d, tanX), dot(d, tanY));
    vec3 r = random3(fp);

    float halfSize = clamp(starMaxSize * r.x, starMinSize, starMaxSize);
    float spaceStarHalfSize = halfSize;
    halfSize *= clamp((d.y - horizonOffset), 0.25, 1.0);
    float dist = max(abs(p.x), abs(p.y)) - halfSize;
    float spaceDist = max(abs(p.x), abs(p.y)) - spaceStarHalfSize;

    float star = clamp(1.0 - dist / 0.001, 0.0, 1.0);
    float spaceStar = clamp(1.0 - spaceDist / 0.001, 0.0, 1.0);
    star *= (1.0 / 0.6) * (dayNight - 0.4);
    star = clamp(star - clamp(sunT * 2.0, 0.0, 1.0), 0.0, 1.0);

    float twinkle = 0.5 * (1.0 + sin(twinkleSpeed * u_Time * r.z));
    twinkle = clamp(twinkle, 0.0, 1.0);
    star *= twinkle;
    spaceStar *= twinkle;

    vec3 starColor = mix(star1, star2, r.y);
    sky = mix(sky, starColor, clamp(star * 2.0 * (dayNight - 0.5), 0.0, 1.0));

    space = mix(space, starColor, spaceStar);

    vec3 blendSkySun = mix(sky, sunSky, pow(sunT, 1.5));

    float spaceStart = 256.0;
    float spaceEnd = 512.0;
    float spaceT = clamp(u_Altitude - spaceStart, 0.0, (spaceEnd - spaceStart)) / (spaceEnd - spaceStart);
    float spaceTRaw = max(u_Altitude - spaceStart, 0.0) / (spaceEnd - spaceStart);

    vec3 final = mix(blendSkySun, space, spaceT);
    outColor = vec4(final, 1.0);
    outColor = outColor * u_Color;
    return;
}
