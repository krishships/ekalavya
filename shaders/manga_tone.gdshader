shader_type canvas_item;
// Own halftone screentone (idea: screen-reading tone shader, like MIT-licensed Joy-less/MangaShader).
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float cell = 7.0;
void fragment() {
	vec2 px = FRAGCOORD.xy;
	vec2 id = floor(px / cell);
	vec2 center = (id + 0.5) * cell;
	vec3 c = textureLod(screen_tex, center * SCREEN_PIXEL_SIZE, 0.0).rgb;
	float l = clamp(dot(c, vec3(0.299, 0.587, 0.114)) * 3.0, 0.0, 1.0);
	float r = (1.0 - l) * cell * 0.72;
	float m = smoothstep(r, r - 1.0, length(px - center));
	COLOR = vec4(vec3(1.0 - m), 1.0);
}
