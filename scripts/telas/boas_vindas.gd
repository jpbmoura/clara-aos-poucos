class_name BoasVindas
extends Tela
## Só na primeira vez que o jogo começa: pergunta o volume e oferece o modo suave, antes da carta de Helena.

signal opcao_mudou

var lista := Lista.new()
var _titulo := Letreiro.new("", 110)
var _sala: Texture2D = load("res://arte/sala.png")

func _ready() -> void:
	_titulo.position = Vector2(540, 250)
	add_child(_titulo)
	lista.position = Vector2(548, 430)
	lista.passo = 82.0
	add_child(lista)
	lista.escolheu.connect(func(_id: String) -> void:
		musica.confirmar()
		Opcoes.apresentadas = true
		Opcoes.salvar()
		seguir.emit())
	lista.passou.connect(func() -> void: musica.passar())
	lista.mudou.connect(_mudou)

func abrir() -> void:
	super()
	_titulo.texto = tr("BOAS_TITULO")
	_titulo.revelar(0.7, 0.3)
	lista.mostrar(_itens(), 0.8)

func _itens() -> Array:
	return [
		Ajustes.linha_idioma(self),
		{ "id": "volume", "texto": tr("BOAS_VOLUME"), "tipo": "barra", "valor": Opcoes.musica },
		{ "id": "suave", "texto": tr("OPCAO_SUAVE"), "tipo": "chave", "valor": int(Opcoes.suave), "nomes": [tr("OPCAO_NAO"), tr("OPCAO_SIM")] },
		{ "id": "seguir", "texto": tr("BOAS_SEGUIR"), "tipo": "acao" }]

func refletir() -> void:
	lista.trocar(_itens())

## O volume daqui vale para a música e os efeitos; as opções separam os dois.
func _mudou(id: String, v: int) -> void:
	if id == "volume":
		Ajustes.mudar("musica", v)
		Ajustes.mudar("efeitos", v)
	else:
		Ajustes.mudar(id, v)
	opcao_mudou.emit()
	if id == "idioma":
		_titulo.texto = tr("BOAS_TITULO")
		lista.trocar(_itens())
	musica.passar()

func adiantar() -> bool:
	if lista.pronta():
		return false
	_titulo.completar()
	lista.completar()
	return true

func clicar(p: Vector2) -> void:
	if not adiantar():
		lista.clicar(p - lista.position)

func mover(p: Vector2, apertado: bool) -> void:
	lista.mover(p - lista.position, apertado)

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_accept") and adiantar():
		return true
	return lista.tecla(ev)

func _draw() -> void:
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(0.45, 0.45, 0.5) * Color(Color.WHITE * trecho(0.0, 0.5), 1.0))
	var a := trecho(1.2, 1.7)
	txt(tr("BOAS_SUAVE_DICA"), 548, 800, 38, Color(AREIA, a))
	txt(tr("BOAS_DEPOIS"), 548, 856, 38, Color(AREIA, a * 0.8))
