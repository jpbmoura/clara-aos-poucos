shader_type canvas_item;
// Água em blocos, com espuma na beira. O nível vem de mare.gd.
uniform float nivel = 999.0;
uniform float agora = 0.0;
uniform float aviso = 0.0;       // 1 = vai subir: uma linha de espuma marca até onde
uniform float alta = 27.0;
uniform float descendo = 0.0;
uniform int lado = 0;            // de onde a água vem: 0 baixo, 1 direita, 2 cima, 3 esquerda
const vec2 GRADE = vec2(288.0, 162.0);

float acaso(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float onda(float x) { return sin(x * 0.35 + agora * 1.3) * 0.7 + sin(x * 0.13 - agora * 0.8) * 0.9; }

void fragment() {
	vec2 q = (floor(UV * GRADE) + 0.5) / 3.0;      // em blocos, com passo de um pixel da pintura
	if (lado == 1) q = q.yx;                       // daqui em diante, y cresce para dentro da água
	else if (lado == 2) q.y = 54.0 - q.y;
	else if (lado == 3) q = vec2(q.y, 96.0 - q.x);
	float fim = lado == 1 || lado == 3 ? 96.0 : 54.0;
	float fundo = q.y - nivel - onda(q.x);
	vec4 c = vec4(0.0);
	if (fundo > 0.0) {
		float faixa = step(0.72, fract(q.y * 0.27 + sin(q.x * 0.22 + agora * 0.9) * 0.35 - agora * 0.12));
		float grao = acaso(floor(vec2(q.x * 0.9 + agora * 2.0, q.y * 3.0)));
		c = vec4(mix(vec3(0.10, 0.27, 0.52), vec3(0.05, 0.13, 0.33), clamp(fundo / 22.0, 0.0, 1.0)), 0.66);
		c.rgb += vec3(0.07, 0.13, 0.19) * faixa * step(0.45, grao);
		float espuma = 1.0 - smoothstep(0.55, 1.0, fundo + 0.4 * acaso(floor(q * 3.0) + floor(agora * 5.0)));
		c = mix(c, vec4(0.93, 0.98, 1.0, 0.96), espuma);
		c = mix(c, vec4(0.62, 0.80, 0.95, 0.85), step(1.4, fundo) * step(fundo, 1.75) * 0.8);
	} else if (descendo > 0.5 && fundo > -5.0) {   // areia molhada, com restos de espuma
		c = vec4(0.55, 0.75, 0.95, 0.16 * (1.0 + fundo / 5.0) + 0.5 * step(0.965, acaso(floor(q * 3.0))));
	}
	if (aviso > 0.5) {
		// setas largas andam da borda de onde a água vem até onde ela chega
		float meio = abs(fract(q.x / 24.0) - 0.5) * 24.0;
		float ponta = fract((q.y - meio * 0.8 + agora * 9.0) / 9.0);
		if (q.y > alta + 1.0 && meio < 5.0 && ponta < 0.24) c = vec4(0.45, 0.68, 1.0, 0.5);
		c = mix(c, vec4(0.45, 0.68, 1.0, 0.75), step(fim - 1.0, q.y));
		float l = abs(q.y - alta - onda(q.x));
		if (l < 0.35 && fract(q.x * 0.25 - agora * 0.8) < 0.55) c = vec4(0.75, 0.9, 1.0, 0.45 + 0.4 * sin(agora * 12.0) * 0.5);
	}
	COLOR = c;
}
