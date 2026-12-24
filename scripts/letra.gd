class_name Letra
extends RefCounted
## O tamanho das letras, conforme a opção "Tamanho do texto". No grande, cada frase cresce até onde o lugar dela deixa e nunca passa dele.

const AUMENTO := 1.3
const TETO := 48               ## o que já é maior que isto não precisa crescer
const FOLGA := 16.0            ## para a frase não encostar na borda

static func largura(fonte: Font, s: String, tam: int) -> float:
	return fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x

## O tamanho pretendido, sem olhar o espaço.
static func alvo(tam: int, teto := TETO) -> int:
	return maxi(tam, mini(roundi(tam * AUMENTO), teto)) if Opcoes.texto_grande else tam

## Para uma frase de uma linha: entre `tam` e o tamanho pretendido, o maior que cabe em `larg`.
static func linha(fonte: Font, s: String, tam: int, larg: float, teto := TETO) -> int:
	var t := alvo(tam, teto)
	while t > tam and largura(fonte, s, t) > larg - FOLGA:
		t -= 1
	return t

## O mesmo para um parágrafo que ocupa a caixa `area`.
static func bloco(fonte: Font, s: String, tam: int, area: Vector2) -> int:
	var t := alvo(tam)
	while t > tam and fonte.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, area.x, t).y > area.y:
		t -= 1
	return t
