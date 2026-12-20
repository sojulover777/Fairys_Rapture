shader_type canvas_item;

// Скорость движения тумана
uniform float speed = 0.03;
// Масштаб "клубов" тумана
uniform float scale = 2.5;
// Плотность тумана
uniform float opacity = 0.4;

// Простая процедурная генерация шума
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
	// Смещаем UV со временем для анимации
	vec2 uv = UV;
	uv.x += TIME * speed;
	
	// Генерируем несколько слоев шума для объема
	float n = noise(uv * scale);
	n += noise(uv * scale * 2.0 + vec2(TIME * speed * 0.5, 0.0)) * 0.5;
	
	// Создаем градиент прозрачности снизу вверх (туман гуще внизу)
	float gradient = 1.0 - uv.y; 
	gradient = pow(gradient, 2.0); // Делаем градиент более резким
	
	// Итоговая прозрачность
	float alpha = n * gradient * opacity;
	
	// Цвет тумана (бледно-серый с легкой синевой для готики)
	vec3 fog_color = vec3(0.0, 0.0, 0.0); 
	
	COLOR = vec4(fog_color, alpha);
}
