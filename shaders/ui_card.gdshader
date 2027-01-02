shader_type canvas_item;
render_mode unshaded;
// EKALAVYA — soft-edged card: a pool of darkness, not a box.
// Use on the settings card and the map panel instead of a Panel/StyleBoxFlat.

uniform vec4  fill      : source_color = vec4(0.071, 0.043, 0.094, 1.0); // #120B18
uniform float alpha     : hint_range(0.0, 1.0) = 0.88;
uniform float feather   : hint_range(0.0, 64.0) = 18.0;  // px of soft edge
uniform vec2  rect_size = vec2(448.0, 280.0);            // match the Control's size
uniform float top_sheen : hint_range(0.0, 0.2) = 0.04;   // lighter at the top

void fragment() {
	vec2 p = UV * rect_size;
	float edge = min(min(p.x, rect_size.x - p.x), min(p.y, rect_size.y - p.y));
	float k = clamp(edge / max(feather, 0.001), 0.0, 1.0);
	k = k * k * (3.0 - 2.0 * k);                 // smoothstep
	vec3 col = fill.rgb * (1.0 + top_sheen * (1.0 - UV.y));
	COLOR = vec4(col, alpha * k);
}
