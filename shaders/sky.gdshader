shader_type canvas_item;
// Painted sky: three-stop gradient, sun or moon with halo, stars, slow clouds.
uniform vec4 top : source_color;
uniform vec4 mid : source_color;
uniform vec4 low : source_color;
uniform vec4 disc : source_color;
uniform vec2 disc_pos = vec2(0.7, 0.4);
uniform float disc_r = 24.0;
uniform float stars = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	vec3 c = uv.y < 0.55 ? mix(top.rgb, mid.rgb, smoothstep(0.0, 0.55, uv.y))
		: mix(mid.rgb, low.rgb, smoothstep(0.55, 0.92, uv.y));
	float d = length((uv - disc_pos) * vec2(640.0, 360.0));
	c += disc.rgb * exp(-d / (disc_r * 2.6)) * 0.45;
	c = mix(c, disc.rgb, smoothstep(disc_r + 1.0, disc_r - 1.0, d));
	vec2 cell = floor(uv * vec2(160.0, 90.0));
	vec2 dot_uv = fract(uv * vec2(160.0, 90.0)) - 0.5;
	float s = step(0.985, hash(cell)) * smoothstep(0.26, 0.08, length(dot_uv)) * stars * (1.0 - uv.y);
	c += vec3(s * (0.55 + 0.45 * sin(TIME * 2.0 + hash(cell + 3.0) * 30.0)));
	float n = noise(uv * vec2(4.0, 11.0) + vec2(TIME * 0.015, 0.0));
	n += 0.5 * noise(uv * vec2(9.0, 23.0) + vec2(TIME * 0.03, 2.0));
	c = mix(c, low.rgb, smoothstep(0.85, 1.35, n) * 0.35);
	// brush-banding, so it reads as paint rather than a gradient
	c += (noise(uv * vec2(22.0, 140.0)) - 0.5) * 0.028;
	COLOR = vec4(c, 1.0);
}
