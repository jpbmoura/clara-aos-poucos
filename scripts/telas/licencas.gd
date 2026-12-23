class_name Licencas
extends Rolagem
## Atribuições que as licenças exigem: fontes e Godot. As gravações da música são CC0. Os textos estão em dados/licencas.json; os das fontes, em fontes/OFL*.txt.

const FONTES: Array[String] = ["OFL", "OFL-Kalam", "OFL-FusionPixel", "OFL-LongCang"]

var _alto := 0.0               ## onde entra a próxima linha

func _montar() -> void:
	_alto = 0.0
	_por(tr("MENU_LICENCAS"), 96, CREME, 130.0)
	var d: Dictionary = (load("res://dados/licencas.json") as JSON).data
	for parte: Dictionary in Idioma.parte("licencas", d.partes):
		_por(parte.titulo, 34, OURO, 58.0)
		for l: String in parte.linhas:
			_por(l, 42, CREME, 54.0)
		_alto += 62.0
	_por(tr("LICENCAS_FONTES"), 34, OURO, 56.0)
	_fontes()
	_alto += 62.0
	_por(tr("LICENCAS_GODOT"), 34, OURO, 56.0)
	_texto(Engine.get_license_text())
	_parada = 900.0

## O aviso de cada fonte e, uma vez só, a licença, que é a mesma para todas.
func _fontes() -> void:
	var licenca := ""
	for f in FONTES:
		var s := FileAccess.get_file_as_string("res://fontes/%s.txt" % f)
		var corte := s.find("This Font Software is licensed")
		_texto(s.left(corte).strip_edges())
		if licenca == "":
			licenca = s.substr(corte)
	_alto += 30.0
	_texto(licenca)

func _texto(s: String) -> void:
	for l in s.strip_edges().split("\n"):
		_por(l, 34, AREIA, 40.0)

func _por(s: String, tam: int, cor: Color, desce: float) -> void:
	for pedaco in Idioma.linhas(s, fonte, tam, 1400.0):
		_linhas.append([pedaco, _alto, tam, cor])
		_alto += desce
