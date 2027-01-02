shader_type canvas_item;
// A drifting band of mist between parallax layers.
uniform vec4 tint : source_color;
uniform float speed = 0.02;
uniform float density = 0.5;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * vec2(5.0, 2.0) + vec2(TIME * speed, 0.0);
	float n = noise(p) * 0.65 + noise(p * 2.7 - vec2(TIME * speed * 1.5, 0.0)) * 0.35;
	float band = smoothstep(0.0, 0.6, UV.y) * smoothstep(1.0, 0.7, UV.y);
	COLOR = vec4(tint.rgb, band * smoothstep(0.25, 0.85, n) * density);
}
