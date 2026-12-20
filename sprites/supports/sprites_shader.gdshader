shader_type canvas_item;

uniform vec4 specular_color : source_color = vec4(1.0, 0.85, 0.7, 1.0);
uniform float specular_power = 12.0;   // резкость блика
uniform float specular_strength = 0.6; // яркость блика
uniform float moisture = 0.5;          // общая "влажность" (0..1)
uniform vec2 light_dir = vec2(-0.4, -0.6); // направление света

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	
	// Вычисляем градиент яркости — имитация нормали
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float lum_r = dot(texture(TEXTURE, UV + vec2(1.0/tex_size.x, 0.0)).rgb, vec3(0.299,0.587,0.114));
	float lum_d = dot(texture(TEXTURE, UV + vec2(0.0, 1.0/tex_size.y)).rgb, vec3(0.299,0.587,0.114));
	
	vec2 grad = vec2(lum_r - lum, lum_d - lum);
	float grad_len = length(grad);
	
	// Блик появляется там, где градиент направлен к источнику света
	float spec = pow(max(dot(normalize(grad + 0.001), normalize(light_dir)), 0.0), specular_power);
	spec *= grad_len * 8.0; // блики только на выпуклых краях
	
	vec3 final_rgb = tex.rgb + specular_color.rgb * spec * specular_strength * moisture;
	COLOR = vec4(final_rgb, tex.a);
}
