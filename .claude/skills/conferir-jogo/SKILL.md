---
name: conferir-jogo
description: Confere o jogo antes de entregar, commitar ou publicar uma mudança - importa, testa save e textos, simula quatro partidas, tira telas e exporta. Use depois de qualquer alteração em código, dados, arte ou áudio.
---

# Conferir o jogo

1. Ache o Godot 4.8 (`godot --version`). No macOS costuma ser `/Applications/Godot.app/Contents/MacOS/Godot`. Sem ele, baixe o 4.8-stable das versões do GitHub `godotengine/godot`.
   O `gdlint` é opcional: `pip install gdtoolkit` (regras em `.gdlintrc`). Sem ele, o script avisa e segue. Não rode `gdformat`: ele reescreve os arquivos inteiros.
2. Rode, da raiz do projeto:

   | Mudou | Comando |
   |---|---|
   | texto, desenho, som | `sh ferramentas/conferir.sh <godot> rapido` |
   | regra, número, mancha, quadro | `sh ferramentas/conferir.sh <godot> completo` |
   | vai entregar uma versão | `sh ferramentas/conferir.sh <godot> exportar` (pede os modelos de exportação do 4.8) |

3. Leia o resultado das partidas:
   - "igual à referência": a mudança não alterou o jogo. É o esperado em refatoração, texto e arte.
   - "DIFERENTE": a mudança alterou o ritmo ou a ordem dos sorteios. Se não era a intenção, é defeito. Se era, compare os minutos (`grep VENCEU`) com os da skill `balancear-arvore` e só então regrave com `--gravar`.
4. Se algo visível mudou, olhe uma tela. Em máquina sem monitor, ponha `xvfb-run -a -s "-screen 0 1920x1080x24"` na frente e `--rendering-driver opengl3 --audio-driver Dummy` antes do `--`:

   `<godot> --path . --resolution 1920x1080 -- --demo --quadro=2 --forte --foto=<pasta>`

   `--quadro` conta de 0 (3 é a segunda tela de A Praia). `--ver=2` abre o menu, 3 a carta, 4 a árvore, 5 a vitória, 6 o fim, 7 o final. `--limpo` começa perto do nó. `--demo` não grava o progresso. A pasta de `--foto` precisa existir.

Na entrega, diga o que foi conferido e o que não foi. Estes testes não cobrem som, sensação do controle nem desempenho em computador fraco.
