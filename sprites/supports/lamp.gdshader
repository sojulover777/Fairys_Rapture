shader_type canvas_item;
render_mode blend_add;

// Скорость движения тумана
uniform float speed = 0.03;
// Масштаб "клубов" тумана
uniform float scale = 2.5;
// Плотность тумана (яркость света)
uniform float opacity = 0.4;

// Мерцание лампочки
uniform float flicker_speed = 8.0;
uniform float flicker_intensity = 0.15;

// Покачивание источника света
uniform float sway_amount = 0.02;
uniform float sway_speed = 1.5;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	
	// Покачивание UV (имитация качающейся лампочки)
	float sway = sin(TIME * sway_speed) * sway_amount;
	uv.x += sway * (1.0 - uv.y); // чем ниже, тем сильнее качание
	
	// Смещаем UV со временем для анимации
	uv.x += TIME * speed;
	
	// Генерируем несколько слоев шума для объема
	float n = noise(uv * scale);
	n += noise(uv * scale * 2.0 + vec2(TIME * speed * 0.5, 0.0)) * 0.5;
	
	// Создаем градиент прозрачности снизу вверх
	float gradient = 1.0 - uv.y; 
	gradient = pow(gradient, 2.0);
	
	// Мерцание лампочки (быстрый шум + синус)
	float flicker = sin(TIME * flicker_speed) * 0.5 + 0.5;
	flicker = mix(1.0, flicker, flicker_intensity);
	
	// Итоговая яркость
	float brightness = n * gradient * opacity * flicker;
	
	// Цвет света (тёплый жёлто-оранжевый для лампочки)
	vec3 light_color = vec3(1.0, 0.85, 0.6); 
	
	COLOR = vec4(light_color * brightness, brightness);
}
