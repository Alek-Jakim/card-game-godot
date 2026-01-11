shader_type canvas_item;

uniform float glow_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV);

	float a = base.a;
	float edge =
		texture(TEXTURE, UV + vec2( 1.0, 0.0) * TEXTURE_PIXEL_SIZE).a +
		texture(TEXTURE, UV + vec2(-1.0, 0.0) * TEXTURE_PIXEL_SIZE).a +
		texture(TEXTURE, UV + vec2( 0.0, 1.0) * TEXTURE_PIXEL_SIZE).a +
		texture(TEXTURE, UV + vec2( 0.0,-1.0) * TEXTURE_PIXEL_SIZE).a;

	float glow = clamp(edge - a, 0.0, 1.0) * glow_strength;

	COLOR = base + glow_color * glow;
}