shader_type canvas_item;
render_mode unshaded;
// EKALAVYA — menu scrim: vertical gradient + vignette + faint film grain.
// Sits over the painted sunset plate, under every UI node.
// Replace the old halftone/paper overlay with this.

uniform vec4  tint          : source_color = vec4(0.082, 0.051, 0.118, 1.0); // #150D1E
uniform vec4  vignette_tint : source_color = vec4(0.051, 0.031, 0.078, 1.0); // #0D0814
uniform float alpha_top     : hint_range(0.0, 1.0) = 0.40;  // y = 0.00
uniform float alpha_upper   : hint_range(0.0, 1.0) = 0.50;  // y = 0.30
uniform float alpha_mid     : hint_range(0.0, 1.0) = 0.66;  // y = 0.55  (option band)
uniform float alpha_low     : hint_range(0.0, 1.0) = 0.84;  // y = 0.80
uniform float alpha_bottom  : hint_range(0.0, 1.0) = 0.92;  // y = 1.00
uniform float vignette_alpha: hint_range(0.0, 1.0) = 0.35;
uniform float vignette_inner: hint_range(0.0, 2.0) = 0.45;
uniform float grain         : hint_range(0.0, 0.2) = 0.05;  // 0 = off
uniform float grain_fps     : hint_range(0.0, 30.0) = 8.0;  // 0 = static grain

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ramp(float y) {
	if (y < 0.30) return mix(alpha_top,   alpha_upper,  y / 0.30);
	if (y < 0.55) return mix(alpha_upper, alpha_mid,   (y - 0.30) / 0.25);
	if (y < 0.80) return mix(alpha_mid,   alpha_low,   (y - 0.55) / 0.25);
	return               mix(alpha_low,  alpha_bottom,(y - 0.80) / 0.20);
}

void fragment() {
	float y = UV.y;
	float a = ramp(y);

	// elliptical vignette, corners reach r ~ 1.02 on a 16:9 frame
	float r = length((UV - 0.5) * vec2(16.0 / 9.0, 1.0));
	float v = smoothstep(vignette_inner, 1.02, r) * vignette_alpha;

	float total = clamp(a + v, 0.0, 1.0);
	vec3 col = mix(tint.rgb, vignette_tint.rgb, clamp(v / max(a + v, 0.0001), 0.0, 1.0));

	// film grain — one sample per screen pixel, re-rolled at grain_fps
	if (grain > 0.0) {
		float t = grain_fps > 0.0 ? floor(TIME * grain_fps) : 0.0;
		float n = hash21(floor(FRAGCOORD.xy) + t * 37.0);
		col += vec3(n) * grain;
	}

	COLOR = vec4(col, total);
}
