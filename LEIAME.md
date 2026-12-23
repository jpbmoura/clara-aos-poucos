# Clara, aos Poucos

Jogo incremental em Godot 4.8. Por enquanto, quadros 1 a 5. Regras de trabalho em `CLAUDE.md`; tarefas comuns em `.claude/skills/`.

- Conferir tudo: `sh ferramentas/conferir.sh <godot> [rapido|completo|exportar]`.
- Progresso salvo: pasta `ClaraAosPoucos`, em `%APPDATA%` no Windows e `~/Library/Application Support` no macOS. Vai em `arvore.json`, com duas cópias; um arquivo estragado é guardado à parte.

- Árvore: `dados/arvore.json`, gerado de `ferramentas/arvore/` com `node ferramentas/exportar_arvore.js ferramentas/arvore`. Não editar à mão. Regras de compra e revelação em `scripts/progresso.gd`; desenho, câmera e clique em `scripts/bancada.gd`; ficha do pote em `scripts/atelie.gd`.
- Cada efeito é lido por `prog.efeito("id")`, que já devolve porcentagem como fração. Todos os potes funcionam, menos o último (vermelho da fita), que é só da Despedida. Os das tintas do quadro 4 em diante só aparecem quando esses quadros existirem; para vê-los antes, use `--tem=vela:1,pendulo:1`.
- Tinta: uma por quadro restaurado. Preços são os da árvore aprovada; o que foi ajustado para o ritmo bater com ela é `dureza` e `vida_no`, em `dados/quadros.json`.
- Conferir uma tela parada: `-- --demo --ver=4 --saldo=900 --tem=forca:2,largura:1 --foto=<pasta>` (2 menu, 3 carta, 4 árvore, 5 vitória, 6 fim).
- A maré alterna: um ciclo entra por baixo e o seguinte por cima, e cada run começa pelo lado oposto ao da anterior. `baixa` e `alta` são contadas a partir do lado seco. Testes: `--medo` (robô cauteloso), `--pobre` (metade da árvore) e a coluna `sujo=` (sujeira em cada sexto da parede, de cima para baixo).
- Maré: `scripts/mare.gd` e `mare.gdshader`; números em `dados/quadros.json`, campo `mare` (batidas de cada fase, alturas em blocos, manchas trazidas, solvente que vaza por segundo). Cada tela é uma entrada em `quadros`; `atalho` é a árvore de quem começa direto na Praia.
- Pinturas: 288x162 (3x3 pixels por bloco). O jogo aceita 96x54 ou 288x162. Trocar o PNG basta.
- Música: Choro com refrão (lá menor, 80 bpm) em seis camadas que nunca param (`audio/choro-*.ogg`, `dados/musica.json`, volumes em `MISTURA`, `scripts/musica.gd`). A maré conta batidas da música (`musica.batida`) e `ritmo_ref`, em `dados/quadros.json`, guarda o andamento em que cada quadro foi ajustado, para o dano por segundo não mudar.
- Menu: o mesmo tema, só no piano (camada `piano`, feita por `ferramentas/piano.py`). Run: com a batida. Árvore: abafado.
- Créditos obrigatórios, CC BY 3.0: Salamander Grand Piano, de Alexander Holm; tonejs-instruments, de Nicholaus P. Brosowsky (violoncelo de flcellogrl, violão de quartertone, violino e contrabaixo da VSCO 2).
- Teclas 4 e 5 no menu, só no editor: vão direto a O Batizado e a O Quintal com a árvore típica (`atalhos`), sem gravar progresso.
- Demãos: `demaos`, em `dados/quadros.json`, é quantas camadas de azul há por bloco; a última é a pintura nítida e as de cima são cal lisa, desenhada em `parede.gdshader`. O respingo cresce e o pixel por camada cai na mesma proporção, então a duração não muda.
- Nó: guarda o dano entre as runs (`no_vida` no save). Duração alvo da luta, somadas as runs: 15, 18, 20 e 25 s nos quadros 1 a 4 (GDD); a coluna `luta=` das partidas simuladas mede, sem contar o tempo debaixo da água. `teto_no`, em `dados/ondas.json`, limita o que o verniz e a corrente tiram dele de uma vez.
- Manchas em par (quadro 4, aprovada por Jota): `scripts/manchas/gemea.gd`, números em `tipos.gemea` de `dados/ondas.json`.
- Controle: `scripts/controle.gd` move o pincel na run (alavanca esquerda ou direcional). Testado só por código, sem controle de verdade.
- Balanços (quadro 5, proposta sem aprovação): `scripts/manchas/balanco.gd` e `no_balanco.gd`, números em `tipos.balanco` e `tipos.no_balanco`. Uma tela pode ter chances próprias para cada mancha: campo `sorteio` em `dados/quadros.json`.
- Teto de manchas na tela: `limite`, em `dados/ondas.json`. Com 60, Enxame, Nuvem e Salão cheio no máximo perdiam de 20 a 35% dos estouros; com 120, no máximo 6%. O que não cabe espera a vez.
- Tecla G: um ou dois golpes por batida.

- Abrir: importe `project.godot` no Godot 4.8 e aperte F5.
- Regra: manchas saem da sujeira e atacam o cursor em ondas. Cada estouro limpa o quadro à volta, e o que foi limpo fica limpo. O solvente é a vida e o tempo da run. Com 92% limpo, o nó acorda como chefe.
- `dados/ondas.json`: tipos de mancha (tamanho, vida, velocidade, valor, quanto limpa) e ritmo das ondas. `dados/quadros.json`: nomes, cartas, pistas, dureza e vida do nó.
- `scripts/manchas.gd` ondas, física e dano; `scripts/manchas/` um arquivo por tipo, chefe incluído; `jogo.gd` regras e fases; `parede.gd` blocos limpos; `progresso.gd` árvore e arquivo salvo; `atelie.gd` telas entre as runs; `musica.gd` relógio e música.
- `audio/` e a moldura são provisórios.
- Simular: `ferramentas/simular.sh <godot> <pasta> [opções]`. Outras opções depois de `--`: `--demo`, `--forte`, `--limpo`, `--praia`, `--tela2`, `--quadro=1`, `--hab=1.6`, `--foto=<pasta>`.
- Página: exporte Web e rode `python3 ferramentas/preparar_pagina.py <pasta>`.
- Fonte: Jersey 15, licença OFL (`fontes/OFL.txt`).
- Arte: `arte-fonte/` guarda os `.aseprite` e os scripts que os geram; o Godot ignora essa pasta.
