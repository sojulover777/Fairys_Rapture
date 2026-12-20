shader_type canvas_item;

// Захватываем текстуру всего экрана
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;

// Настройки эффектов
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.4;
uniform float chromatic_aberration : hint_range(0.0, 0.02) = 0.002;
uniform float grain_intensity : hint_range(0.0, 0.2) = 0.05;

// Процедурный шум для зернистости
float random(vec2 st) {
	return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
	// Используем SCREEN_UV вместо обычного UV, так как мы рендерим экран
	vec2 uv = SCREEN_UV;
	vec2 center = vec2(0.5);
	float dist = distance(uv, center);

	// 1. Хроматическая аберрация (разделение каналов)
	vec2 offset = (uv - center) * chromatic_aberration;
	float r = texture(SCREEN_TEXTURE, uv + offset).r;
	float g = texture(SCREEN_TEXTURE, uv).g;
	float b = texture(SCREEN_TEXTURE, uv - offset).b;
	vec3 color = vec3(r, g, b);

	// 2. Виньетка (затемнение краев)
	float vignette = 1.0 - (dist * vignette_strength);
	color *= vignette;

	// 3. Зернистость (шум)
	float noise = random(uv * 1000.0 + TIME * 100.0);
	color += (noise - 0.5) * grain_intensity;

	COLOR = vec4(color, 1.0);
}
