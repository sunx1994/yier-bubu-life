shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec2 left_center;
uniform vec2 right_center;
varying vec3 point;

void vertex() {
    point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float shade(vec2 p, float side) {
    float w = exp(-dot(p, p * vec2(0.86, 1.04))) * 0.14;
    vec2 cast = p - vec2(0.28, -0.13);
    w += 0.11 * exp(-dot(cast, cast * vec2(1.6, 5.0)));
    p.y -= 0.04;
    p.y += p.x * side * 0.17;
    p.x = abs(p.x) - 0.26;
    w += 0.37 * exp(-dot(p, p * vec2(19.0, 11.0)));
    return w;
}

void fragment() {
    vec2 st = SCREEN_UV - vec2(0.5, 0.42);
    vec3 bg = mix(vec3(0.995,0.944,0.861),vec3(0.866,0.753,0.716),dot(st,st)*1.32);
    float shadow = shade(point.xz-left_center, 1.0) + shade(point.xz-right_center, -1.0);
    ALBEDO = bg * (1.0 - vec3(0.81, 0.99, 1.12) * shadow);
    if (!OUTPUT_IS_SRGB) { ALBEDO = pow(ALBEDO, vec3(2.2)); }
}
