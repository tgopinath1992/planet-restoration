shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// The planet. The three numbers of the game decide how much sea, plants, ice and clouds it has.
uniform sampler2D map : filter_linear_mipmap, repeat_enable;   // R height, G detail, B clouds
uniform vec3 state = vec3(0.0);   // air, water, soil
uniform vec3 dry_a : source_color = vec3(0.7, 0.35, 0.2);
uniform vec3 dry_b : source_color = vec3(0.45, 0.2, 0.15);
uniform vec3 sea_a : source_color = vec3(0.2, 0.6, 0.8);
uniform vec3 sea_b : source_color = vec3(0.05, 0.25, 0.55);
uniform float clock = 0.0;
uniform vec4 trouble = vec4(0.0);
uniform int kind = 0;
uniform vec4 wave[4];
uniform vec3 wave_color[4];
varying vec3 at;
varying float high;

vec2 place(vec3 q) { return vec2(atan(q.x, q.z) / 6.2831853 + 0.5, 0.5 - asin(clamp(q.y, -1.0, 1.0)) / 3.14159265); }
float level() { return mix(0.18, 0.49, smoothstep(0.0, 0.85, state.y)); }

void vertex() {
	at = normalize(VERTEX);
	float h = textureLod(map, place(at), 0.0).r;
	high = h;
	VERTEX = at * (1.0 + max(h, level()) * 0.12 - 0.065);
	vec3 e1 = normalize(cross(at, vec3(0.01, 1.0, 0.02)));
	vec3 e2 = cross(at, e1);
	float s = 0.03;
	float a = max(textureLod(map, place(normalize(at + e1 * s)), 0.0).r, level());
	float b = max(textureLod(map, place(normalize(at + e2 * s)), 0.0).r, level());
	float c = max(h, level());
	NORMAL = normalize(at - e1 * (a - c) * 0.12 / s * 1.4 - e2 * (b - c) * 0.12 / s * 1.4);
}

void fragment() {
	vec3 q = normalize(at);
	vec2 uv = place(q);
	vec2 dx = dFdx(q.xz);
	vec3 m = textureLod(map, uv, 0.0).rgb;
	float h = m.r;
	float sea = level();
	float wet = smoothstep(sea + 0.006, sea - 0.006, h);
	vec3 land = mix(dry_b, dry_a, smoothstep(0.3, 0.68, m.g));
	float lush = smoothstep(0.0, 0.16, state.z * 1.25 - abs(h - 0.53) * 0.9 - (1.0 - m.g) * 0.45 + 0.05) * smoothstep(0.0, 0.2, state.z);
	vec3 grass = mix(vec3(0.16, 0.42, 0.09), vec3(0.4, 0.62, 0.16), smoothstep(0.35, 0.65, m.g));
	land = mix(land, grass, lush);
	land = mix(land, vec3(0.86, 0.74, 0.5), smoothstep(sea + 0.035, sea + 0.008, h) * smoothstep(0.2, 0.5, state.y));
	land = mix(land, vec3(0.5, 0.45, 0.4), smoothstep(0.66, 0.74, h) * 0.8);
	float ice = smoothstep(0.84, 0.9, abs(q.y) + (m.g - 0.5) * 0.16) * smoothstep(0.1, 0.4, state.y);
	ice = max(ice, smoothstep(0.76, 0.82, h) * smoothstep(0.1, 0.5, state.y));
	land = mix(land, vec3(0.92, 0.95, 1.0), ice);
	float deep = smoothstep(0.0, 0.2, sea - h);
	vec3 water = mix(sea_a, sea_b, deep);
	float foam = smoothstep(0.018, 0.0, sea - h) * (0.6 + 0.4 * sin(clock * 2.0 + m.g * 40.0));
	water = mix(water, vec3(0.9, 0.97, 1.0), foam * 0.75);
	water = mix(water, vec3(0.85, 0.93, 1.0), ice * 0.9);
	ALBEDO = mix(land, water, wet);
	ROUGHNESS = mix(0.9, 0.18 + ice * 0.5, wet);
	SPECULAR = mix(0.15, 0.6, wet);
	float d = distance(q, trouble.xyz);
	float t = smoothstep(0.62, 0.15, d + (m.b - 0.5) * 0.3) * trouble.w;
	if (kind == 1) { ALBEDO = mix(ALBEDO, vec3(0.6, 0.62, 0.05) * (0.7 + 0.5 * sin(clock * 3.0 + m.g * 30.0)), t); }
	else if (kind == 2) { ALBEDO = mix(ALBEDO, vec3(0.12, 0.05, 0.03), t); EMISSION += vec3(1.0, 0.3, 0.03) * t * smoothstep(0.45, 0.65, m.g + 0.12 * sin(clock * 5.0 + m.b * 30.0)); }
	else { ALBEDO = mix(ALBEDO, dry_a, t * 0.8); }
	for (int i = 0; i < 4; i++) {
		float r = (1.0 - wave[i].w) * 0.55;
		float k = distance(q, wave[i].xyz);
		EMISSION += wave_color[i] * wave[i].w * (smoothstep(0.05, 0.0, abs(k - r)) + 0.35 * smoothstep(r, 0.0, k));
	}
}
