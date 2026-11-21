shader_type canvas_item;

const vec4 highlight_color = vec4(0.9, 0.9, 0.9, 1.0);

void fragment() {
	float time = mod(1.0 * TIME, 1);
	if (abs(UV.x - time) < TEXTURE_PIXEL_SIZE.x) {
		COLOR.rgba = highlight_color;
	}
}
