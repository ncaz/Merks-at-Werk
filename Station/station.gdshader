shader_type canvas_item;

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 weak_color : source_color = vec4(1.0, 1.0, 0.1, 0.5);
uniform float weak_strength : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed = 4.0;

void fragment() {
	vec4 tex = COLOR;
	float pulse = 0.2 + 0.2 * sin(TIME * pulse_speed);
	vec3 col = mix(tex.rgb, weak_color.rgb, weak_strength * pulse * 0.6);
	col = mix(col, flash_color.rgb, flash_amount);
	COLOR = vec4(col, tex.a);
}