shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, diffuse_lambert_wrap, specular_disabled;
// Clouds that drift over the planet, a little above it.
uniform sampler2D map : filter_linear, repeat_enable;
uniform float much = 0.0;
uniform float clock = 0.0;
varying vec3 at;
void vertex() { at = normalize(VERTEX); }
void fragment() {
	vec3 q = normalize(at);
	float a = clock * 0.02;
	q.xz = vec2(q.x * cos(a) - q.z * sin(a), q.x * sin(a) + q.z * cos(a));
	float n = textureLod(map, vec2(atan(q.x, q.z) / 6.2831853 + 0.5, 0.5 - asin(clamp(q.y, -1.0, 1.0)) / 3.14159265), 0.0).b;
	float e = mix(0.95, 0.58, much);
	ALBEDO = vec3(1.0);
	EMISSION = vec3(0.08, 0.1, 0.14);
	ALPHA = smoothstep(e, e + 0.17, n) * 0.88 * smoothstep(0.0, 0.1, much);
}
