class_name Novidades
extends RefCounted
## O que o jogo explica na primeira vez que aparece: cada mancha, cada crosta e cada regra nova.
## Quem decide a hora é licoes.gd; quem mostra é telas/cartao.gd. Tipo novo de mancha precisa de uma linha em `ficha`.
## As já vistas ficam em `frases`, no save, com o prefixo MARCA.

const MARCA := "nova_"
## Já explicadas de outro jeito (a comum, pelas frases da run 1) ou que são parte de outra (os pingos e os golpes de cada crosta).
const SEM_FICHA: Array[String] = ["comum", "pingo", "no", "peca", "poca", "folha", "borra", "laco", "vulto", "passageira"]

static func de(m: Mancha) -> String:
	return "ouro" if m.ouro else m.tipo

## Como o save lembra que ela já foi explicada. As crostas ganharam golpes novos: quem viu o cartão antigo vê o de agora.
static func marca(id: String) -> String:
	return MARCA + id + ("_2" if id.begins_with("no_") else "")

## [título, texto], ou vazio se não há o que explicar.
func ficha(id: String) -> Array[String]:
	match id:
		"gota": return [tr("NOVA_GOTA"), tr("NOVA_GOTA_TEXTO")]
		"borrao": return [tr("NOVA_BORRAO"), tr("NOVA_BORRAO_TEXTO")]
		"farpa": return [tr("NOVA_FARPA"), tr("NOVA_FARPA_TEXTO")]
		"mestre": return [tr("NOVA_MESTRE"), tr("NOVA_MESTRE_TEXTO")]
		"ouro": return [tr("NOVA_OURO"), tr("NOVA_OURO_TEXTO")]
		"verniz": return [tr("NOVA_VERNIZ"), tr("NOVA_VERNIZ_TEXTO")]
		"gemea": return [tr("NOVA_GEMEA"), tr("NOVA_GEMEA_TEXTO")]
		"balanco": return [tr("NOVA_BALANCO"), tr("NOVA_BALANCO_TEXTO")]
		"fila": return [tr("NOVA_FILA"), tr("NOVA_FILA_TEXTO")]
		"roda": return [tr("NOVA_RODA"), tr("NOVA_RODA_TEXTO")]
		"trem": return [tr("NOVA_TREM"), tr("NOVA_TREM_TEXTO")]
		"abrigo": return [tr("NOVA_ABRIGO"), tr("NOVA_ABRIGO_TEXTO")]
		"no_investe": return [tr("RUN_NO"), tr("NOVA_NO_INVESTE_TEXTO")]
		"no_mobile": return [tr("RUN_NO"), tr("NOVA_NO_MOBILE_TEXTO")]
		"no_poca": return [tr("RUN_NO"), tr("NOVA_NO_POCA_TEXTO")]
		"no_par": return [tr("RUN_NO"), tr("NOVA_NO_PAR_TEXTO")]
		"no_balanco": return [tr("RUN_NO"), tr("NOVA_NO_BALANCO_TEXTO")]
		"no_fila": return [tr("RUN_NO"), tr("NOVA_NO_FILA_TEXTO")]
		"no_roda": return [tr("RUN_NO"), tr("NOVA_NO_RODA_TEXTO")]
		"no_janela": return [tr("RUN_NO"), tr("NOVA_NO_JANELA_TEXTO")]
		"no_colo": return [tr("RUN_NO"), tr("NOVA_NO_COLO_TEXTO")]
		"no_atelie": return [tr("RUN_NO"), tr("NOVA_NO_ATELIE_TEXTO")]
		"pano": return [tr("NOVA_PANO"), tr("NOVA_PANO_TEXTO")]
		"evapora": return [tr("NOVA_EVAPORA"), tr("NOVA_EVAPORA_TEXTO")]
		"mao": return [tr("NOVA_MAO"), tr("NOVA_MAO_TEXTO")]
	return []
