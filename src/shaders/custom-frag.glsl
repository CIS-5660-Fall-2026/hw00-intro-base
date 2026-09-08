#version 300 es
precision highp float;

uniform vec4 u_Color;
   
in vec4 fs_Pos;
in vec4 fs_Nor;  
in vec4 fs_LightVec;
in vec4 fs_Col;

out vec4 out_Col;   // final output color

vec3 random3( vec3 p );
float worleyNoise( vec3 p );

void main() {
    vec4 diffuseColor = u_Color;    // material base color (before shading)

    float diffuseTerm = dot(normalize(fs_Nor), normalize(fs_LightVec));     // calculate the diffuse term for Lamber shading
    float ambientTerm = 0.2;

    float lightIntensity = diffuseTerm + ambientTerm;

    float p = worleyNoise(fs_Pos.xyz);

    vec3 col = mix(diffuseColor.rgb, vec3(p), 0.5); // mix Lambert shading with Worley noise

    out_Col = vec4(col * lightIntensity, diffuseColor.a);    // compute final shaded color
}

vec3 random3( vec3 p ) {
    return fract(
        sin(vec3(
        dot(p, vec3(127.1, 311.7, 113.0)),
        dot(p, vec3(269.5, 183.3, 1.0)),
        dot(p, vec3(419.2, 371.9, 57.0)))
        * 43758.5453));
}

float worleyNoise( vec3 p ) {
    vec3 pInt = floor(p);
    vec3 pFract = fract(p);
    float minDist = sqrt(3.0);    // minimum distance initialized to max 

    for(int z = -1; z <= 1; ++z) {
        for(int y = -1; y <= 1; ++y) {
            for(int x = -1; x <= 1; ++x) {
                vec3 neighbor = vec3(float(x), float(y), float(z)); // direction in which neighbor cell lies
                vec3 point = random3(pInt + neighbor);  // get the Voroni centerpoint for the neighboring cell
                vec3 diff = neighbor + point - pFract;  // distance between fragment coord and neighbor's Voroni point
                float dist = length(diff);
                minDist = min(minDist, dist);
            }
        }
    }

    return minDist;
}