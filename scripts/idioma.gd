class_name Idioma
extends RefCounted
## Em que língua o jogo está. As frases da interface vêm de dados/textos.csv; cartas, nomes e a árvore, de dados/idiomas/<id>.json,
## que cobre os textos em português dos outros JSON. Tom e glossário de cada língua: ferramentas/localizacao.md.

const TODOS: Array[String] = ["pt_BR", "en", "es", "zh"]
const NOMES: Array[String] = ["Português", "English", "Español", "简体中文"]
const LETRAS: Array[String] = ["K", "M", "B", "T", "Qa"]      ## mil, milhão, bilhão, trilhão, quatrilhão
const LETRAS_ZH: Array[String] = ["万", "亿", "万亿"]      ## o chinês conta de dez mil em dez mil: 10^4, 10^8, 10^12
const MILHAR := { "pt_BR": ".", "en": ",", "es": " ", "zh": "," }
const DECIMAL := { "pt_BR": ",", "en": ".", "es": ",", "zh": "." }
const NAO_COMECA := "，。！？、；：）》”’…—"      ## sinais que não podem abrir uma linha
const NAO_TERMINA := "（《“‘"

static var atual := "pt_BR"
static var textos := {}        ## o arquivo da língua atual; vazio em português
static var _fontes: Array[Font] = []

## A língua do sistema, se o jogo a tiver; senão, inglês.
static func do_sistema() -> String:
	var l := OS.get_locale_language()
	for id in TODOS:
		if id.get_slice("_", 0) == l:
			return id
	return "en"

static func usar(id: String) -> void:
	_completar_fontes()
	atual = id if id in TODOS else "pt_BR"
	TranslationServer.set_locale(atual)
	textos = {} if atual == "pt_BR" else (load("res://dados/idiomas/%s.json" % atual) as JSON).data

## Uma parte do arquivo da língua, ou o texto em português quando ela não existe.
static func parte(nome: String, original: Variant) -> Variant:
	return textos.get(nome, original)

## As fontes do jogo não têm caracteres chineses: o que faltar nelas sai destas.
static func _completar_fontes() -> void:
	if not _fontes.is_empty():
		return
	for par: Array in [["Jersey15-Regular.ttf", "FusionPixel12-SC.woff2"], ["Kalam-Regular.woff2", "LongCang-assinatura.woff2"]]:
		var f: Font = load("res://fontes/" + par[0])
		f.fallbacks = [load("res://fontes/" + par[1])] as Array[Font]
		_fontes.append(f)

# ---------- números ----------

## Inteiro com os milhares separados.
static func inteiro(v: float) -> String:
	var s := str(floori(v))
	var r := ""
	while s.length() > 3:
		r = MILHAR[atual] + s.right(3) + r
		s = s.left(-3)
	return s + r

## Números grandes, abreviados: 1.2K, 37M, 1.2B, 4T. Até 9.999 vai o número inteiro. O ponto é o mesmo em todas as línguas;
## em chinês, as unidades são 万 e 亿: 1.23万, 3700万, 12亿.
## Arredonda para baixo, para o saldo nunca parecer maior que um preço que ele não paga.
static func curto(v: float) -> String:
	if v < 10000.0:
		return inteiro(v)
	var letras := LETRAS_ZH if atual == "zh" else LETRAS
	var salto := 10000.0 if atual == "zh" else 1000.0
	var i := 0
	while v >= salto and i < letras.size():
		v /= salto
		i += 1
	# 1.23万: com saltos de dez mil, uma casa só esconderia diferenças de até mil
	var casas := 2 if atual == "zh" and v < 10.0 else 1
	var escala := pow(10.0, casas)
	return String.num(floorf(v * escala + 0.0001) / escala, casas).trim_suffix(".0") + letras[i - 1]

## Uma casa depois da vírgula.
static func decimal(v: float) -> String:
	return ("%.1f" % v).replace(".", DECIMAL[atual])

## Quanto um pote faz. {} é o lugar do número, e "{} jump|{} jumps" traz singular e plural.
## Com o número do nível seguinte, só o que está colado ao número se repete: "+20% > +44% de força".
static func medida(numero: String, unidade: String, seguinte := "") -> String:
	var formas := unidade.split("|")
	var ultimo := seguinte if seguinte != "" else numero
	var forma := formas[0 if ultimo == "1" else formas.size() - 1]
	var palavras := forma.split(" ")
	for i in palavras.size():
		if palavras[i].contains("{}"):
			var de := palavras[i].replace("{}", numero)
			palavras[i] = de if seguinte == "" else "%s > %s" % [de, palavras[i].replace("{}", seguinte)]
	return " ".join(palavras)

# ---------- quebra de linha ----------

static func ideograma(c: String) -> bool:
	return c != "" and c.unicode_at(0) >= 0x2E80

## Quebra o texto na largura. O português separa por espaços; o chinês pode quebrar entre dois caracteres.
static func linhas(s: String, fonte: Font, tam: int, largura: float) -> Array[String]:
	var r: Array[String] = []
	var l := ""
	for p in _pedacos(s):
		if l != "" and fonte.get_string_size((l + p).strip_edges(false), HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > largura:
			r.append(l.strip_edges(false))
			l = ""
		l += p
	r.append(l)
	return r

static func _pedacos(s: String) -> Array[String]:
	var r: Array[String] = []
	var p := ""
	for i in s.length():
		p += s[i]
		var segue := s[i + 1] if i + 1 < s.length() else ""
		var corta := s[i] == " " or ((ideograma(s[i]) or ideograma(segue)) and not (segue in NAO_COMECA) and not (s[i] in NAO_TERMINA) and segue != " ")
		if corta or segue == "":
			r.append(p)
			p = ""
	return r
