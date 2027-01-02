shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, shadows_disabled;
// The thin light of the air round the planet.
uniform vec3 sky : source_color = vec3(0.4, 0.7, 1.0);
uniform float much = 0.0;
void fragment() {
	float d = clamp(dot(-NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = sky * pow(smoothstep(0.0, 0.5, d), 2.2) * (0.12 + 0.95 * much);
}
