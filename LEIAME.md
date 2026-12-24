# Clara, aos Poucos

Jogo incremental em Godot 4.8. Os dez quadros e o final estão no jogo. Regras de trabalho em `CLAUDE.md`; tarefas comuns em `.claude/skills/`.

- Conferir tudo: `sh ferramentas/conferir.sh <godot> [rapido|completo|exportar]`.
- Progresso salvo: pasta `ClaraAosPoucos`, em `%APPDATA%` no Windows e `~/Library/Application Support` no macOS. Vai em `arvore.json`, com duas cópias; um arquivo estragado é guardado à parte.

- Árvore: `dados/arvore.json`, gerado de `ferramentas/arvore/` com `node ferramentas/exportar_arvore.js ferramentas/arvore`. Não editar à mão. Regras de compra e revelação em `scripts/progresso.gd`; desenho, câmera e clique em `scripts/bancada.gd`; ficha do pote em `scripts/atelie.gd`.
- Cada efeito é lido por `prog.efeito("id")`, que já devolve porcentagem como fração. Todos os potes funcionam. Para começar com algum já comprado, use `--tem=vela:1,pendulo:1`.
- Tinta: uma por quadro restaurado. Preços são os da árvore aprovada; o que foi ajustado para o ritmo bater com ela é `dureza` e `vida_no`, em `dados/quadros.json`.
- Conferir uma tela parada: `-- --demo --ver=4 --saldo=900 --tem=forca:2,largura:1 --foto=<pasta>` (2 menu, 3 carta, 4 árvore, 5 vitória, 6 fim, 7 final).
- A maré alterna: um ciclo entra por baixo e o seguinte por cima, e cada run começa pelo lado oposto ao da anterior. `baixa` e `alta` são contadas a partir do lado seco. Testes: `--medo` (robô cauteloso), `--pobre` (metade da árvore) e a coluna `sujo=` (sujeira em cada sexto da parede, de cima para baixo).
- Maré: `scripts/mare.gd` e `mare.gdshader`; números em `dados/quadros.json`, campo `mare` (batidas de cada fase, alturas em blocos, manchas trazidas, solvente que vaza por segundo). Cada tela é uma entrada em `quadros`; `atalho` é a árvore de quem começa direto na Praia.
- Pinturas: 288x162 (3x3 pixels por bloco). O jogo aceita 96x54 ou 288x162. Trocar o PNG basta.
- Música: Choro com refrão (lá menor, 80 bpm) em seis camadas que nunca param (`audio/choro-*.ogg`, `dados/musica.json`, volumes em `MISTURA`, `scripts/musica.gd`). A maré conta batidas da música (`musica.batida`) e `ritmo_ref`, em `dados/quadros.json`, guarda o andamento em que cada quadro foi ajustado, para o dano por segundo não mudar. Cada quadro tem seu tema (campo `tema` em `quadros.json`), todos em lá menor, com o mesmo andamento e duração, e `abrir_tema()` troca de um para o outro sem parar. Além do Choro há três melodias, com número de 1 (leve) a 3 (triste): Poeira de luz (`poeira`), Recado (`recado`) e Fim de tarde (`tarde`), feitas por `ferramentas/melodias.py`. A batida é a do Choro. O arranjo de O Batizado vem de `ferramentas/quadros_musica.py`.
- Temas previstos para os quadros que faltam: Baile `tarde-2`, Estação `recado-2`, Colo `poeira-3`, Ateliê `tarde-3`. Já estão em `audio/`.
- Menu e carta final: o Choro, só no piano (camada `piano`, feita por `ferramentas/piano.py`). Run: com a batida. Árvore: abafado.
- Gravações dos instrumentos, todas CC0 (sem exigência de crédito): piano Steinway B da VCSL e violino, violoncelos e contrabaixo da VSCO 2 CE, as duas da Versilian Studios; violão clássico espanhol, do FreePats. Endereços em `ferramentas/temas.py`.
- Teclas no menu, só no editor, sem gravar progresso: 3 a 9 vão a A Praia, O Batizado, O Quintal, A Escola, O Baile, A Estação e O Colo, e 0 a O Ateliê, com a árvore típica (`atalho`, `atalhos`); C abre o final.
- Telas fora da run: `scripts/telas/`, uma por arquivo, todas filhas de `Tela`. `atelie.gd` abre e fecha. Peças comuns: `letreiro.gd` (título que se limpa bloco a bloco), `escrita.gd` (texto letra a letra), `papel.gd` (carta), `plaqueta.gd` (nome e ano), `quadro.gd` (moldura e quadro como o jogador o deixou), `lista.gd` (opções por mouse, setas ou controle).
- Nas telas, um clique termina a animação e o seguinte avança. Tamanho mínimo de letra: 34 (exigência do Steam Deck).
- Controle fora da run: `scripts/telas/direcional.gd` liga os botões às ações `ui_*` e transforma a alavanca em passos. Na árvore, a tabela de botões é a do GDD: direcional ou setas andam pelos potes, a alavanca leva o cursor, A (ou Enter) compra, Y (ou espaço) começa a run, B volta, Start abre as opções, LB e RB mudam o zoom e a alavanca direita arrasta a árvore. Na run, só as alavancas e Start valem. `Direcional.no_controle` diz se o último movimento foi do controle. Nunca testado num controle de verdade.
- Opções: `scripts/telas/opcoes.gd`, gravadas em `opcoes.cfg`, fora do progresso. As linhas de cada página estão em `ajustes.gd`.
- Conforto (página dentro das opções): tremor, clarões e partículas de 0 a 10, contraste das manchas, tamanho do texto e solvente estendido (`solvente_estendido`, em `dados/ondas.json`). O modo suave é um atalho que baixa os três primeiros. Efeito novo que pisque multiplica pela força de `Opcoes.claroes`; partícula nova passa por `Particulas.soltar`, que já corta. Para ver uma tela com elas: `-- --demo --conforto=contraste:1,letra:1`.
- Texto grande: `scripts/letra.gd` aumenta cada frase até onde o lugar dela deixa. Em `Tela`, `txt()` já faz isso; quem usa `draw_string` direto chama `Letra`.
- Pausa: Esc ou perder o foco. A run congela, a música segue abafada e a volta conta até fechar um compasso, para a maré e o golpe forte não saírem do lugar.
- Fundos das telas: `python3 arte-fonte/interface.py` (sala, mesa, envelope, luminária).
- Parede da casa: `scripts/telas/parede_casa.gd`, no menu a partir do segundo quadro. Mostra quantas pistas faltam em cada quadro pronto; parar o cursor sobre uma delas a encontra. A limpeza final de um quadro paga as pistas que faltavam, mas não as marca como achadas (nas partidas simuladas, marca). Com as 30, aparece `arte/desenho_clara.png`.
- Caderno: `scripts/telas/caderno.gd`, aberto pela bancada (C, ou X no controle) e, terminada a história, pelo menu. Guarda a primeira carta, os bilhetes e as cartas já recebidos e compara cada parte pronta com e sem o azul. Não grava nada: tudo sai do progresso. A carta final só entra depois do último nó. `--ver=8` o abre parado.
- Final: `scripts/telas/final.gd`, uma carta (`dados/final.json`) e os créditos (`dados/creditos.json`). O quadro é a última tela de O Ateliê, `arte/atelie3_verdadeira.png`.
- Demo: quadros 1 a 3. `scripts/demo.gd` e `dados/demo.json` dizem onde ela para, qual pote acende no fim e o endereço da página da loja (`pagina`; vazio, o botão do fim volta ao menu). Abrir no editor: `-- --versao-demo`. Exportar para Windows e navegador: `python3 ferramentas/exportar_demo.py <godot>`, que monta uma cópia sem as cartas, pinturas e músicas dos quadros seguintes e confere que nenhum desses textos foi junto. Não exporte as predefinições "Demo" direto pelo editor: levariam o jogo inteiro.
- Save da demo: `demo.json`, na mesma pasta do jogo completo, que nunca é tocado por ela. Sem save próprio, o jogo completo pergunta no menu se quer continuar de onde a demo parou. No Steam Deck as pastas podem ser separadas, e a demo do navegador não passa o progresso para o computador: não prometer na loja antes de testar.
- Vídeo das telas: `<godot> --path . --write-movie saida/telas.avi --fixed-fps 30 -s res://testes/teste_telas.gd -- --devagar --so=abertura` (menu, abertura, pausa, carta, fim ou final).
- Demãos: `demaos`, em `dados/quadros.json`, é quantas camadas de azul há por bloco; a última é a pintura nítida e as de cima são cal lisa, desenhada em `parede.gdshader`. O respingo cresce e o pixel por camada cai na mesma proporção, então a duração não muda.
- Nó: guarda o dano entre as runs (`no_vida` no save). Duração alvo da luta, somadas as runs: 15, 18, 20 e 25 s nos quadros 1 a 4 (GDD); a coluna `luta=` das partidas simuladas mede, sem contar o tempo debaixo da água. `teto_no`, em `dados/ondas.json`, limita o que o verniz e a corrente tiram dele de uma vez.
- Manchas em par (quadro 4, aprovada por Jota): `scripts/manchas/gemea.gd`, números em `tipos.gemea` de `dados/ondas.json`.
- Controle: `scripts/controle.gd` move o pincel na run (alavanca esquerda; a direita, devagar), com a velocidade das opções. Testado só por código, sem controle de verdade.
- Primeiros minutos: `scripts/licoes.gd`. A run 1 ensina por passos (`guiada` segura as ondas), só acaba com o preço da Força e cada frase aparece uma vez (`frases` no save). Do quadro 2 em diante, a mancha inédita vem sozinha na primeira onda (`estreia`); não é preciso texto de regra.
- As partidas de referência só batem linha a linha em Linux x86. Num Mac ARM elas se separam depois de 20 e poucas runs, por arredondamento: compare só o tempo total.
- Filas (quadro 6): `scripts/manchas/fila.gd` e `no_fila.gd`, números em `tipos.fila` e `tipos.no_fila`. O campo `papel` diz ao desenho quem é líder, meio, última ou solta.
- Abrigos (quadro 9, proposta sem aprovação): `scripts/manchas/abrigo.gd` e `no_colo.gd`, números em `tipos.abrigo` e `tipos.no_colo`. `abrigo` aponta quem guarda a mancha; `escala` amplia o desenho das que crescem.
- O pano (quadro 10, proposta sem aprovação): `scripts/pano.gd`, com `pano.gdshader`, e `scripts/manchas/no_atelie.gd`; números em `pano` e `tipos.no_atelie`. Vale nas telas com o campo `pano`. Só esconde: não muda dano nem movimento.
- Trens (quadro 8): `scripts/manchas/trem.gd` e `no_janela.gd`, números em `tipos.trem` e `tipos.no_janela`. `livre` deixa a mancha sair da tela; `fechada` a protege.
- Rodas (quadro 7): `scripts/manchas/roda.gd` e `no_roda.gd`, números em `tipos.roda` e `tipos.no_roda`. Trocam de sentido no compasso da música.
- Balanços (quadro 5): `scripts/manchas/balanco.gd` e `no_balanco.gd`, números em `tipos.balanco` e `tipos.no_balanco`. Uma tela pode ter chances próprias para cada mancha: campo `sorteio` em `dados/quadros.json`.
- Teto de manchas na tela: `limite`, em `dados/ondas.json`. Com 60, Enxame, Nuvem e Salão cheio no máximo perdiam de 20 a 35% dos estouros; com 120, no máximo 6%. O que não cabe espera a vez.
- Línguas: português, inglês, espanhol e chinês simplificado. `scripts/idioma.gd` escolhe e lê; textos, tom e glossário em `ferramentas/localizacao.md`. Na primeira vez vale a língua do sistema, ou inglês; quem já jogava continua em português. `-- --idioma=en` abre numa língua sem gravar.
- Tecla G: um ou dois golpes por batida.

- Abrir: importe `project.godot` no Godot 4.8 e aperte F5.
- Regra: manchas saem da sujeira e atacam o cursor em ondas. Cada estouro limpa o quadro à volta, e o que foi limpo fica limpo. O solvente é a vida e o tempo da run. Com 92% limpo, o nó acorda como chefe.
- `dados/ondas.json`: tipos de mancha (tamanho, vida, velocidade, valor, quanto limpa) e ritmo das ondas. `dados/quadros.json`: nomes, cartas, pistas, dureza e vida do nó.
- `scripts/manchas.gd` ondas, física e dano; `scripts/manchas/` um arquivo por tipo, chefe incluído; `jogo.gd` regras e fases; `parede.gd` blocos limpos; `progresso.gd` árvore e arquivo salvo; `atelie.gd` bancada e troca de telas; `musica.gd` relógio e música.
- `audio/` é provisório.
- `painel.gd`: barras e números da run, encaixados nas faixas da moldura. A moldura sai de `arte-fonte/moldura.py`, com o buraco da pintura em (96, 54) e 1728x972.
- Simular: `ferramentas/simular.sh <godot> <pasta> [opções]`. Outras opções depois de `--`: `--demo`, `--forte`, `--limpo`, `--praia`, `--tela2`, `--quadro=1`, `--hab=1.6`, `--foto=<pasta>`.
- Página: exporte Web e rode `python3 ferramentas/preparar_pagina.py <pasta>`.
- Fontes: Jersey 15 (`fontes/OFL.txt`) e Kalam, na assinatura de Helena (`fontes/OFL-Kalam.txt`). Em chinês, Fusion Pixel 12 (`fontes/OFL-FusionPixel.txt`) e, na assinatura, Long Cang (`fontes/OFL-LongCang.txt`). Todas são OFL.
- Arte: `arte-fonte/` guarda os `.aseprite` e os scripts que os geram; o Godot ignora essa pasta.
