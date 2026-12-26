class_name Mancha
extends RefCounted
## O que toda mancha tem. Cada tipo é um arquivo nesta pasta, com o mesmo nome que usa em dados/ondas.json,
## e muda só o que faz diferente. Números (vida, tamanho, velocidade) ficam nos dados.

var campo: Manchas             ## onde ela vive: dá acesso ao cursor, à maré e às outras
var tipo := ""
var p := Vector2.ZERO
var v := Vector2.ZERO
var meia := 24.0
var hp := 1.0
var cheio := 1.0
var giro := 0.0
var vgiro := 0.0
var clarao := 0.0
var nasce := 0.8               ## segundos de aviso antes de poder ferir e ser ferida
var idade := 0.0
var mira := Vector2.ZERO       ## direção de uma investida já anunciada; o desenho mostra a linha
var veloz := 80.0
var normal := 1.0              ## a vida dela na primeira onda: quem tem mais do que isso rende mais
var valor := 1.0
var limpa := 1.0               ## quanto do quadro ela limpa ao estourar
var morta := false
var molhada := false           ## debaixo da água: não ataca e o golpe não alcança
var encalhe := 0.0             ## segundos presa na areia depois que a água desce; sofre o dobro
var livre := false             ## pode sair da tela: a borda não a segura
var fechada := false           ## coberta por algo do quadro: não fere nem é ferida
var abrigo: Mancha             ## quem a guarda, em O Colo; enquanto isso é ela que a leva
var escala := 1.0              ## para as que crescem: quantas vezes o desenho
var quieta := false            ## não se mexe nem fere: a primeira mancha do jogo
var ouro := false              ## Pepita: vale várias (`dourada`, em ondas.json)
var par: Mancha                ## a outra ponta do fio, nas que vêm ligadas
var caida := 0.0               ## segundos até a outra ponta refazer esta; enquanto isso não fere nem é ferida
var pino := Vector2.INF        ## onde a corda se prende, nas que balançam
var intocavel := false         ## nada a fere nem conta como golpe: só o tempo a tira dali
var resguardo := 1.0           ## parte do dano que chega a ela; abaixo de 1, o desenho escurece
var espelho: Mancha            ## quem ela imita, nos falsos nós de O Baile: o desenho copia a vida dele
var espera := {}               ## ferramenta -> hora em que ela pode ferir esta mancha de novo

# o que cada tipo pode mudar no _init
var cor := Manchas.TINTA
var inimiga := true            ## conta para a onda acabar e solta pingos ao estourar
var ocupa := true              ## tem corpo: bate na borda, molha e é alvo; falso para tiros
var fere := true               ## tira solvente ao encostar no centro do cursor
var empilha := false           ## pode ficar por cima das outras
var fragil := false            ## estoura no primeiro golpe, em qualquer quadro e onda
var firme := false             ## chefe: não é empurrada, não cresce com a onda, ignora o Sal
var anel := false              ## contorno a mais, para as que importam
var folga_agua := 0.4          ## quanto precisa afundar para contar como molhada
var tempo_encalhe := 3.4
var validade := INF            ## segundos até sumir sozinha
var validade_agua := INF

## Quanto ela rende ao estourar. Cada tipo já vale pelo trabalho que dá; onda alta, líder e casca grossa somam a isso.
func vale() -> float:
	return valor * pow(maxf(1.0, cheio / normal), float(campo.regras.dificil)) * (float(campo.regras.dourada) if ouro else 1.0)

## Muda a velocidade v, a cada quadro, fora da água. dir e dist apontam para o cursor.
func mover(dt: float, dir: Vector2, _dist: float) -> void:
	var desvio := dir.rotated(sin(idade * 1.7 + vgiro * 5.0) * 0.7)
	v = v.lerp(desvio * veloz, minf(1.0, dt * 2.2))

## Chamado nas quatro batidas do compasso (0 é a forte), também debaixo da água.
func compasso(_tempo: int) -> void:
	pass

## Chamado quando ela aparece no campo por conta de uma onda ou do quadro, já no lugar. É onde nasce a outra ponta do fio.
func ao_nascer() -> void:
	pass

## Quanto dura a queda, para o desenho.
func prazo() -> float:
	return 1.0

## A vida acabou: ela estoura mesmo?
func cede() -> bool:
	return true

## Puxa as duas pontas até a distância do fio, cada uma com metade do caminho.
func esticar(fio: float, dt: float, rigidez: float) -> void:
	var d := par.p - p
	var dist := maxf(d.length(), 1.0)
	p += d / dist * (dist - fio) * 0.5 * minf(1.0, dt * rigidez)

## Leva a mancha pelo arco de uma corda presa no pino. Embaixo na batida forte, nas pontas duas batidas depois.
func balancar(corda: float, abre: float, batidas: float, dt: float) -> void:
	var g := abre * sin(TAU * campo.batida / batidas)
	v = ((pino + Vector2(sin(g), cos(g)) * corda - p) / dt).limit_length(2600.0)

## O melhor lugar para esperar por ela; usado pelo jogador automático.
func onde_bater() -> Vector2:
	return p

## Chamado uma vez, depois que o jogo pagou por ela.
func ao_estourar(_elo: int) -> void:
	pass

## Chamado quando encosta no centro do cursor.
func ao_tocar() -> void:
	v = (p - campo.alvo).normalized() * 420.0

## Dano que ela de fato sofre, contados os upgrades.
func sofrer(dano: float) -> float:
	if hp >= cheio * 0.999:
		return dano * campo.inteira
	if hp < cheio * 0.5:
		return dano * campo.metade
	return dano

func angulo() -> float:
	return giro
