shader_type canvas_item;
// Full-screen finish: paper grain, vignette, hurt and focus grading, ink wipe.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float hurt = 0.0;
uniform float focus = 0.0;
uniform float wipe = 0.0;
uniform float low_hp = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 off = (uv - 0.5) * (hurt * 0.018 + focus * 0.004);
	vec3 c = vec3(texture(screen_tex, uv + off).r, texture(screen_tex, uv).g, texture(screen_tex, uv - off).b);
	float g = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(g) * vec3(0.86, 0.95, 1.18), focus * 0.65);
	// gentle filmic contrast
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.22);
	c += (noise(UV * vec2(640.0, 360.0) * 0.9) - 0.5) * 0.055;
	c += (noise(UV * vec2(96.0, 54.0)) - 0.5) * 0.035;
	float d = length((UV - 0.5) * vec2(1.15, 1.0));
	c *= 1.0 - smoothstep(0.42, 0.85, d) * (0.5 + focus * 0.25);
	float edge = smoothstep(0.3, 0.75, d);
	c = mix(c, vec3(0.55, 0.02, 0.04), edge * clamp(hurt * 0.8 + low_hp * (0.35 + 0.15 * sin(TIME * 4.0)), 0.0, 0.85));
	// ink wipe between panels
	float n = noise(UV * vec2(9.0, 5.0)) * 0.6 + noise(UV * vec2(31.0, 18.0)) * 0.4;
	float ink = smoothstep(0.0, 0.08, wipe * 1.35 - (n * 0.6 + UV.x * 0.4));
	c = mix(c, vec3(0.035, 0.022, 0.05), ink);
	COLOR = vec4(c, 1.0);
}
