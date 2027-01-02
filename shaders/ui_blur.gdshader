shader_type canvas_item;
render_mode unshaded;
// EKALAVYA — pause/map backdrop: mip-blurred game frame + dark violet dim.
// Put this on a full-rect ColorRect in a CanvasLayer above the game.
// If the web build renders this black (GL Compatibility quirk), set
// blur_lod = 0.0 — the dim alone is the fallback look.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_lod : hint_range(0.0, 5.0) = 2.5;
uniform vec4  tint     : source_color = vec4(0.051, 0.031, 0.078, 1.0); // #0D0814
uniform float dim      : hint_range(0.0, 1.0) = 0.78;

void fragment() {
	vec3 bg = textureLod(screen_tex, SCREEN_UV, blur_lod).rgb;
	COLOR = vec4(mix(bg, tint.rgb, dim), 1.0);
}
