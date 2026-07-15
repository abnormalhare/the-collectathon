shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

uniform vec4 tint_color: source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	float brightness = texture(TEXTURE, UV).r;
	COLOR.rgb = tint_color.rgb * brightness;
	COLOR.a = brightness;
}
