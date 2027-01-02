shader_type canvas_item;
// A small round planet for the cards of the list.
uniform sampler2D map : filter_linear, repeat_enable;
uniform vec3 state = vec3(0.0);
uniform vec3 dry_a : source_color = vec3(0.7);
uniform vec3 dry_b : source_color = vec3(0.4);
uniform vec3 sea_a : source_color = vec3(0.3, 0.6, 0.9);
uniform vec3 sea_b : source_color = vec3(0.1, 0.3, 0.6);
uniform float spin = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.12;
	float l = length(p);
	vec3 n = vec3(p.x, -p.y, sqrt(max(1.0 - l * l, 0.0)));
	float a = spin + TIME * 0.2;
	vec3 q = vec3(n.x * cos(a) - n.z * sin(a), n.y, n.x * sin(a) + n.z * cos(a));
	vec3 m = texture(map, vec2(atan(q.x, q.z) / 6.2831853 + 0.5, 0.5 - asin(clamp(q.y, -1.0, 1.0)) / 3.14159265)).rgb;
	float sea = mix(0.18, 0.49, smoothstep(0.0, 0.85, state.y));
	vec3 c = mix(mix(dry_b, dry_a, smoothstep(0.3, 0.7, m.g)), mix(vec3(0.3, 0.6, 0.25), vec3(0.6, 0.78, 0.35), m.g), smoothstep(0.1, 0.8, state.z));
	c = mix(c, mix(sea_a, sea_b, smoothstep(0.0, 0.2, sea - m.r)), smoothstep(sea + 0.01, sea - 0.01, m.r));
	c = mix(c, vec3(1.0), smoothstep(0.58, 0.66, m.b) * 0.9 * min(state.x, state.y));
	c *= 0.35 + 0.8 * max(dot(n, normalize(vec3(-0.5, 0.55, 0.7))), 0.0);
	COLOR = vec4(c, smoothstep(1.0, 0.97, l));
}
