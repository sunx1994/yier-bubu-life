shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Lab extension of the core velour shader. Default uniforms keep A/B matching
// the core look. Extra shells, region nap, star stamps and highlight keep are
// opt-in from the observation-room actor.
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
uniform float pile_boost = 1.0;
uniform float highlight_keep = 1.0;
uniform float depth_velvet = 0.0;
uniform float shell_layer = 0.0;
uniform float pattern_amount = 0.0;
uniform vec3 pattern_tint = vec3(0.78, 0.90, 0.97);
uniform float night_fill = 0.0;
uniform float wrap_mix = 0.0;
uniform float peak_compress = 0.0;
uniform float grain_only = 0.0;

void vertex() {
    VERTEX += NORMAL * fringe;
}

void fragment() {
    vec3 dye = COLOR.rgb;
    if (OUTPUT_IS_SRGB) {
        dye = mix(12.92 * dye, 1.055 * pow(dye, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), dye));
    }
    ALBEDO = dye;
    ROUGHNESS = roughness;
    SPECULAR = specular;
    float dusk = clamp(1.0 - dot(dye, vec3(0.299, 0.587, 0.114)) * 1.15, 0.0, 1.0);
    if (detailed && fabric > 0.0) {
        vec4 pile = texture(nap, UV * scale_uv);
        vec2 flow = (pile.gb - vec2(0.5)) * vec2(2.0, -2.0);
        float length_mask = facial_uv ? smoothstep(0.10, 0.84, pile.a) : mix(0.62, 0.86, pile.a);
        float grain = pile.r - 0.5 - 0.43 * (pile.a - 0.78);
        if (fringe > 0.0) {
            float facing = dot(NORMAL, VIEW);
            float cut = 0.31 - 0.045 * shell_layer;
            float strand = facial_uv ? pile.a : mix(0.35, 0.9, pile.a);
            if (facing > cut || strand < (0.40 + 0.10 * shell_layer) || grain < (-0.004 - 0.007 * shell_layer)) {
                discard;
            }
        }
        float fibre = grain * fabric * length_mask * pile_boost;
        vec3 tangent_flow = TANGENT * flow.x + BINORMAL * flow.y;
        vec3 n = normalize(mix(NORMAL, VIEW, wrap_mix * 0.38));
        vec3 bend = tangent_flow * (fibre * 0.66 + 0.013 * length_mask * fabric);
        float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), mix(2.8, 2.2, clamp(shell_layer, 0.0, 1.0)));
        float glint = clamp(0.68 + 0.32 * dot(tangent_flow, VIEW), 0.0, 1.0);
        NORMAL = normalize(n + bend);
        float lift = strength * fibre;
        float peak = max(max(dye.r, dye.g), dye.b);
        lift *= mix(1.0, highlight_keep, smoothstep(0.78, 0.98, peak));
        ALBEDO = dye * (1.0 + lift);
        if (fringe > 0.0) {
            ALBEDO *= mix(1.0, 0.90, clamp(shell_layer * 0.16, 0.0, 0.4));
        }
        vec3 fuzz = (0.20 + 0.80 * dye) * (sheen * edge * glint * length_mask * fabric);
        fuzz += dye * depth_velvet * dusk * edge * 0.18;
        EMISSION = fuzz;
    } else if (detailed && grain_only > 0.0) {
        vec4 pile = texture(nap, UV * scale_uv);
        float grain = (pile.r - 0.5) * 0.20 * grain_only;
        ALBEDO = dye * (1.0 + grain);
        float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.4);
        EMISSION = dye * sheen * edge * 0.22;
    }
    if (peak_compress > 0.001) {
        // Compress the base dye, keeping the measured fibre contrast intact.
        float peak = max(max(dye.r, dye.g), dye.b);
        float t = smoothstep(0.84, 0.98, peak);
        ALBEDO *= mix(1.0, mix(1.0, 0.74, peak_compress), t);
        EMISSION *= mix(1.0, mix(1.0, 0.58, peak_compress), t);
    }
    if (pattern_amount > 0.0) {
        // UV2 cells stamp a star on the pajama field. Skip a hash of empty
        // cells, and skip painted daisies/buttons (bright, desaturated vertex
        // color) so stars do not cover the clothing flowers.
        vec2 cell = floor(UV2);
        float cell_keep = step(0.42, fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453));
        vec2 p = fract(UV2) - vec2(0.5);
        float sector = 0.62831853;
        float a = abs(mod(atan(p.x, -p.y + 0.00001) + sector, 2.0 * sector) - sector);
        vec2 folded = length(p) * vec2(sin(a), cos(a));
        float d = dot(folded - vec2(0.0, 0.30), vec2(0.933, 0.36));
        float aa = max(0.012, fwidth(d) * 0.65);
        float stamp = (1.0 - smoothstep(-aa, aa, d)) * cell_keep;
        float luma = dot(dye, vec3(0.299, 0.587, 0.114));
        float sat = max(max(dye.r, dye.g), dye.b) - min(min(dye.r, dye.g), dye.b);
        float flower_mask = smoothstep(0.78, 0.92, luma) * (1.0 - smoothstep(0.08, 0.24, sat));
        stamp *= 1.0 - flower_mask;
        ALBEDO = mix(ALBEDO, pattern_tint, stamp * pattern_amount * 0.58);
    }
    if (night_fill > 0.0) {
        EMISSION += dye * night_fill;
    }
}
