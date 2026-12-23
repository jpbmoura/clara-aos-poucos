shader_type canvas_item;
// O texto sai da sujeira bloco a bloco: primeiro azul, depois na cor dele, como a pintura na run.
uniform float t = 1.0;                  // 0 coberto, 1 limpo
uniform float bloco = 6.0;
uniform vec2 tamanho = vec2(100.0);
uniform float correr = 0.7;             // quanto a limpeza vai da esquerda para a direita; o resto é acaso
uniform vec3 azul : source_color = vec3(0.30, 0.52, 0.72);
varying vec2 p;

float acaso(vec2 c) { return fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453); }

void vertex() { p = VERTEX; }

void fragment() {
	vec2 c = floor(p / bloco);
	float ordem = clamp(c.x * bloco / tamanho.x, 0.0, 1.0) * correr + acaso(c) * (1.0 - correr);
	float k = (t * 1.5 - ordem) / 0.5;
	vec2 q = abs(fract(p / bloco) - 0.5);
	float cabe = step(max(q.x, q.y), 0.5 * smoothstep(0.0, 0.3, k) + step(0.3, k));
	float cor = smoothstep(0.45, 0.6, k);
	float clarao = exp(-abs(k - 0.5) * 9.0) * step(k, 0.98);
	COLOR.rgb = mix(azul, COLOR.rgb, cor) + clarao * 0.35;
	COLOR.a *= cabe * step(0.0, k);
}
