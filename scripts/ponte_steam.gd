class_name PonteSteam
extends RefCounted
## Conversa com a Steam pela extensão GodotSteam. Sem a extensão, sem o cliente aberto ou sem AppID, tudo aqui não faz nada
## e o jogo segue igual. Por isso o objeto é buscado pelo nome: escrever `Steam` impediria o código de compilar sem a extensão.

const OK := 0                  ## SteamAPIInitResult

var ligada := false
var _steam: Object

func ligar(id := app_id()) -> void:
	if id == 0 or not Engine.has_singleton("Steam"):
		return
	_steam = Engine.get_singleton("Steam")
	var r: Dictionary = _steam.steamInitEx(id, true)      # true: a extensão chama os retornos sozinha
	ligada = int(r.get("status", -1)) == OK
	if not ligada:
		print("Steam desligada: ", r.get("verbal", ""))

## `-- --steam=480` testa com o aplicativo de exemplo da Valve; só fora da versão final.
static func app_id() -> int:
	if OS.is_debug_build():
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--steam="):
				return a.trim_prefix("--steam=").to_int()
	return int((load("res://dados/steam.json") as JSON).data.app_id)

## Uma entrega que falhar é refeita na próxima vez que o jogo abrir, porque o save guarda a lista inteira.
func entregar(ids: Array) -> void:
	if not ligada:
		return
	var mudou := false
	for id: String in ids:
		var tem: Dictionary = _steam.getAchievement(id)
		if tem.get("ret", false) and not tem.get("achieved", false):
			mudou = _steam.setAchievement(id) or mudou
	if mudou:
		_steam.storeStats()
