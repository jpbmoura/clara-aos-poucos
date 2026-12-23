class_name Creditos
extends Rolagem
## Por decisão de Jota, só o nome dele (dados/creditos.json). As atribuições obrigatórias ficam em licencas.gd.

func _montar() -> void:
	var d: Dictionary = (load("res://dados/creditos.json") as JSON).data
	_linhas = [
		[tr("TITULO"), 0.0, 120, CREME],
		[d.nome, 220.0, 76, OURO],
		[tr("CREDITOS_OBRIGADO"), 460.0, 52, CREME],
	]
	_parada = 770.0            # o bloco inteiro para no meio da tela
