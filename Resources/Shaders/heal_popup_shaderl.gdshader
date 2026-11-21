shader_type canvas_item;

const vec4 highlight_color = vec4(0.9, 0.9, 0.9, 1.0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
 	if (COLOR.a < 0.0001) {
		if (texture(TEXTURE, vec2(UV.x, UV.y - TEXTURE_PIXEL_SIZE.y)).a > 0.0 
		|| texture(TEXTURE, vec2(UV.x, UV.y + TEXTURE_PIXEL_SIZE.y)).a > 0.0
		|| texture(TEXTURE, vec2(UV.x - TEXTURE_PIXEL_SIZE.x, UV.y)).a > 0.0
		|| texture(TEXTURE, vec2(UV.x + TEXTURE_PIXEL_SIZE.x, UV.y)).a > 0.0) {
			COLOR.rgba = highlight_color;
		}
	}
	else {
		ivec2 pixel_pos = ivec2(UV * (1.0 / TEXTURE_PIXEL_SIZE));
		float size = (1.0 / TEXTURE_PIXEL_SIZE.x + 1.0 / TEXTURE_PIXEL_SIZE.y);
		
		//sin based time, speeds up near middle of animation
		//float theta = TIME * PI * 2.0 * 15.0 / size;
		//float time = 0.5 + 0.5 * sin(theta) * sign(cos(theta));
		
		//mod based time, constant speed
		float time = mod(20.0 * TIME / size, 1);
		
		int time_pixel = int(round(time * size));
		if(pixel_pos.x + pixel_pos.y == time_pixel) {
			COLOR.rgba = highlight_color;
		}
	}
}


//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
