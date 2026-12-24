# Steam: conquistas e nuvem

O jogo abre igual com ou sem a Steam. `scripts/conquistas.gd` decide o que foi ganho e anota no save (campo `conquistas`); `scripts/ponte_steam.gd` manda para a Steam, se ela estiver lá. Na demo (`demo` em `custom_features`) as conquistas só ficam no save, e o jogo completo as entrega ao lê-lo.

- As 21 conquistas: `dados/steam.json`. Nomes e descrições em português ali; nas outras línguas, em `dados/idiomas/`. As de quadro usam o nome do quadro.
- Regra do GDD: nenhum texto cita Clara, irmã, morte ou a cadeira, e nenhum ícone usa o vermelho da fita. `testes/teste_conquistas.gd` confere os textos; `arte-fonte/conquistas.py` avisa se achar vermelho.
- O `id` de uma conquista não muda depois de publicado: quem já a ganhou a perderia.

## Quando houver AppID
1. Escreva o número em `app_id`, em `dados/steam.json`.
2. Instale a extensão GodotSteam (GDExtension) em `addons/godotsteam`, pela [loja do Godot](https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/). A 4.24 foi testada no 4.8 em 24/12/2026: importa, exporta para Windows e, sem o cliente da Steam, o jogo abre normalmente. A exportação Web só avisa que não há versão da extensão para ela.
   No Windows, `steam_api64.dll` e `libgodotsteam.windows.template_release.x86_64.dll` saem ao lado do executável: as duas vão para a Steam junto com ele.
3. No painel, em Stats & Achievements > Achievements > Bulk Import/Export, configure as línguas english, brazilian, spanish, latam e schinese e importe as duas planilhas de `python3 ferramentas/conquistas_steam.py <pasta> <AppID>`. Os cabeçalhos seguem a documentação da Valve, mas nunca foram importados: compare com o modelo vazio que o painel oferece.
4. Envie os 42 ícones de `python3 arte-fonte/conquistas.py <pasta>` (sem o `provas.png`).
5. Publique e abra o jogo pela Steam. Antes disso dá para testar a ligação, sem conquistas, com `-- --steam=480` numa versão de teste e a Steam aberta.
6. Para repetir o teste: Steam aberta com `-console` e `reset_all_stats <AppID>`.

## Nuvem
Auto-Cloud, só no painel: nada muda no código. A Steam baixa o save antes de abrir o jogo e envia depois de fechar.

| Campo | Valor |
|---|---|
| Root | `WinAppDataRoaming` |
| Subdirectory | `ClaraAosPoucos` |
| Pattern | `arvore.json` |
| OS | All OSes |
| Recursive | não |
| Byte quota per user | 1048576 (1 MB; o save mais cheio que geramos tem 50 KB) |
| Number of files per user | 5 |

- Só `arvore.json`. As cópias (`arvore.copia*.json`) existem para o caso de um arquivo estragado neste computador. `opcoes.cfg` fica fora porque volume, brilho e tela cheia são de cada aparelho.
- O save da demo não entra. A Valve desaconselha a nuvem compartilhada enquanto o jogo completo não sai; o jogo completo procura o da demo na pasta local.
- Duas contas da Steam no mesmo usuário do Windows dividem o mesmo save.
- Teste com `testappcloudpaths <AppID>` no console da Steam: jogar num computador, fechar, abrir em outro. No Steam Deck o caminho passa pelo Proton e também precisa ser conferido.

Fontes: [conquistas](https://partner.steamgames.com/doc/features/achievements/ach_guide), [nuvem](https://partner.steamgames.com/doc/features/cloud), [demos](https://partner.steamgames.com/doc/store/application/demos), consultadas em 24/12/2026.
