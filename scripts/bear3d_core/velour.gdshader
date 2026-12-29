shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Linear data, not an albedo texture. R = relief, GB = projected fibre direction,
// A = combed length. The vertical component flips between Blender and glTF.
uniform sampler2D nap : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool detailed = true;
uniform bool facial_uv = false;
uniform float fabric : hint_range(0.0, 1.0) = 1.0;
uniform float roughness = 0.90;
uniform float specular = 0.15;
uniform float scale_uv = 1.0;
uniform float strength = 0.57;
uniform float sheen = 0.085;
uniform float fringe = 0.0;

void vertex() {
    // One very thin silhouette pass on the head. The near-view experiment
    // can supply its own pass without changing the underlying skinned mesh.
    VERTEX += NORMAL * fringe;
}

void fragment() {
    vec3 dye = COLOR.rgb;
    // The exported COLOR_0 data is scene-linear. Compatibility lights in sRGB.
    if (OUTPUT_IS_SRGB) {
        dye = mix(12.92 * dye, 1.055 * pow(dye,vec3(1.0/2.4))-0.055, step(vec3(0.0031308),dye));
    }
    ALBEDO = dye;
    ROUGHNESS = roughness;
    SPECULAR = specular;
    if (detailed && fabric > 0.0) {
        vec4 pile = texture(nap, UV * scale_uv);
        vec2 flow = (pile.gb - vec2(0.5)) * vec2(2.0, -2.0);
        float length_mask = facial_uv ? smoothstep(0.10, 0.84, pile.a) : 0.75;
        // Keep strand contrast, remove the broad length gradient in the bake.
        float grain = pile.r - 0.5 - 0.43 * (pile.a - 0.78);
        if (fringe > 0.0) {
            // Stable cutout in object UVs, no screen-space noise or sorting.
            if (dot(NORMAL, VIEW) > 0.31 || length_mask < 0.5 || grain < -0.004) {
                discard;
            }
        }
        float fibre = grain * fabric * length_mask;
        vec3 tangent_flow = TANGENT * flow.x + BINORMAL * flow.y;
        vec3 n = normalize(NORMAL);
        vec3 bend = tangent_flow * (fibre * 0.66 + 0.013 * length_mask * fabric);
        float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.8);
        float glint = clamp(0.68 + 0.32 * dot(tangent_flow, VIEW), 0.0, 1.0);
        NORMAL = normalize(n + bend);
        ALBEDO = dye * (1.0 + strength * fibre);
        EMISSION = (0.20 + 0.80 * dye) * (sheen * edge * glint * length_mask * fabric);
    }
}
