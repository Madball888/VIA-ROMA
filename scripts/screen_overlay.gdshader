shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform bool pixelated = false;
uniform bool scanlines = false;

void fragment() {
	vec2 uv = SCREEN_UV;
	if (pixelated) {
		uv = (floor(uv * vec2(384.0, 200.0)) + vec2(0.5)) / vec2(384.0, 200.0);
	}
	vec3 color = texture(screen_texture, uv).rgb;
	if (pixelated) {
		color = floor(color * 31.0 + vec3(0.5)) / 31.0;
	}
	if (scanlines && mod(FRAGCOORD.y, 4.0) < 2.0) {
		color *= 0.76;
	}
	COLOR = vec4(color, 1.0);
}
