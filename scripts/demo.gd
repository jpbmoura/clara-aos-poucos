class_name Demo
extends RefCounted
## A versão grátis, que para em A Praia. Números e endereço em dados/demo.json; quem a exporta é ferramentas/exportar_demo.py.
## O progresso dela fica na mesma pasta, em arquivo próprio: assim nunca escreve por cima do save do jogo completo, que sabe trazê-lo.

static var dados: Dictionary = (load("res://dados/demo.json") as JSON).data
## Exportada com a marca "demo", ou aberta no editor com `-- --versao-demo` (`--demo` é o jogador automático).
static var ativa := OS.has_feature("demo") or "--versao-demo" in OS.get_cmdline_user_args()

static func cortar(quadros: Array) -> Array:
	return quadros.filter(func(q: Dictionary) -> bool: return int(q.quadro) <= int(dados.ultimo_quadro))

## O arquivo da demo que corresponde a um do jogo completo.
static func arquivo(do_jogo: String) -> String:
	return do_jogo.replace("arvore", "demo")

## Enquanto a página da loja não existe, o endereço fica vazio e o botão não aparece.
static func tem_pagina() -> bool:
	return str(dados.pagina) != ""

static func abrir_pagina() -> void:
	OS.shell_open(str(dados.pagina))
