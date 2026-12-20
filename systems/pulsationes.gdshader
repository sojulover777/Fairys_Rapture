shader_type canvas_item;

uniform float pulse_speed = 2.0;
uniform float pulse_intensity = 0.05;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	float pulse = sin(TIME * pulse_speed) * pulse_intensity;
	color.rgb += pulse;
	COLOR = color;
}
