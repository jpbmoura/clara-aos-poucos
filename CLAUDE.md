# Clara, aos Poucos

Jogo incremental para a Steam (em inglês, "Clara, Little by Little"). O jogador restaura quadros de uma família movendo só o mouse. Godot 4.8, GDScript, renderizador Compatibility. Fale com Jota em português do Brasil.

## Como o projeto se organiza
- `scripts/jogo.gd`: regras e fases da run. `manchas.gd`: ondas, física e dano; cada tipo em `scripts/manchas/`. `desenho_manchas.gd`: a tinta viva, com as folhas de `arte/manchas/`. `ferramentas.gd`: vela, pêndulo, giz, par, trilho, cantiga e obra. `parede.gd`: blocos limpos. `progresso.gd`: árvore e save. `atelie.gd` e `bancada.gd`: a bancada e a troca de telas. `scripts/telas/`: menu, pausa, abertura, chegada e carta de cada quadro, caderno, escolha do quadro, fim, créditos, licenças e o final. `musica.gd`: relógio e camadas. `demo.gd`: a versão que para em A Praia. `letra.gd`: tamanho do texto. `licoes.gd` e `novidades.gd`: o que o jogo explica na primeira vez que aparece. `moldura.gd`: moldura e conversão da tela para o mundo. `conquistas.gd` e `ponte_steam.gd`: conquistas e ligação com a Steam (`ferramentas/steam.md`).
- `dados/`: `quadros.json`, `ondas.json`, `arvore.json` (gerado), `musica.json`, `steam.json`, `textos.csv`, `idiomas/` (cartas, nomes e árvore em en, es e zh).
- `arte/` e `audio/`: o que o jogo lê. `arte-fonte/`: `.aseprite` e geradores, fora do Godot.
- `ferramentas/` e `testes/`: não vão para o jogo exportado.

## Regras
- Número de jogo fica em `dados/`, não no código.
- Texto que o jogador lê fica em `dados/textos.csv` e entra por `tr("CHAVE")` escrito por extenso. Cartas, nomes de quadros, da árvore, licenças e final ficam nos JSON.
- Para quem joga, os nomes são: crosta (nó, no código), pincel (cursor), pincelada (golpe), rodada (run), pigmento (pixels), pote (upgrade), mancha escura (mestra) e parte (tela). O código fica com os antigos.
- Quatro línguas: chave nova no CSV leva `en`, `es` e `zh`; texto dos JSON leva a versão em `dados/idiomas/`. Tom e glossário em `ferramentas/localizacao.md`.
- Mundo: parede de 96x54 blocos de 20 unidades, desenhada a 90%, o que dá 18 pixels por bloco em 1080p. Posição do mouse passa por `Moldura.para_mundo`.
- O save guarda telas pelo `id`. Mudou o formato: suba `VERSAO`, converta o antigo e teste. Nunca grave por posição na lista.
- As partidas simuladas têm de sair iguais para a mesma semente. Efeito só visual não pode sortear número durante a simulação.
- Código e comentários em português, funções curtas, comentário só para o que o código não mostra.
- História: antes do fim, nada revela a morte de Clara nem explica a fita, a cadeira vazia ou a frase do pai.
- Decisões de história, árvore, música e arte são de Jota. Proponha, não troque.
- Antes de entregar, use a skill `conferir-jogo`.

## A resolver antes de publicar
- Créditos do jogo (`dados/creditos.json`): só o nome de Jota, por decisão dele. Atribuição obrigatória (fontes OFL, Godot) fica na tela de licenças, nas opções do menu: `dados/licencas.json` e `fontes/OFL*.txt`.
- Gravações de instrumentos: só CC0, como as de hoje (lista no `LEIAME.md`), para não exigir crédito.
- A Steam pede declaração do uso de IA na arte e na música.
- Pesquisa de marca registrada do nome.
