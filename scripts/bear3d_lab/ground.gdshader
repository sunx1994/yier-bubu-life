shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec3 grass_a = vec3(0.47, 0.63, 0.33);
uniform vec3 grass_b = vec3(0.62, 0.76, 0.40);
uniform vec3 dirt = vec3(0.62, 0.54, 0.40);
uniform float path_half = 1.18;
uniform vec2 left_center = vec2(100.0, 100.0);
uniform vec2 right_center = vec2(100.0, 100.0);
varying vec3 world;

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float blob(vec2 p) {
    float w = exp(-dot(p, p * vec2(0.92, 1.08))) * 0.22;
    vec2 cast_v = p - vec2(0.22, -0.10);
    w += 0.10 * exp(-dot(cast_v, cast_v * vec2(1.5, 4.4)));
    return w;
}

void fragment() {
    float n = 0.5 + 0.16 * sin(world.x * 1.15 + world.z * 0.82) + 0.10 * sin(world.x * 4.4) * sin(world.z * 3.7);
    float patch = 0.5 + 0.5 * sin(world.x * 0.31 + world.z * 0.22);
    vec3 col = mix(grass_a, grass_b, n);
    col = mix(col, grass_a * 0.90, smoothstep(0.72, 0.96, patch));
    float path = 1.0 - smoothstep(path_half, path_half + 0.18, abs(world.x));
    vec3 packed = mix(dirt, dirt * 0.82, 0.5 + 0.5 * sin(world.z * 9.0));
    col = mix(col, packed, path);
    float shadow = blob(world.xz - left_center) + blob(world.xz - right_center);
    ALBEDO = col * (1.0 - vec3(0.55, 0.62, 0.48) * shadow);
    ROUGHNESS = mix(0.92, 0.78, path);
    SPECULAR = 0.04;
}
