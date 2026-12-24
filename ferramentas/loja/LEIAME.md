# Imagens e vídeos da Steam

Tudo sai do próprio jogo: as capas usam o desenho em vetor de `arte-fonte/`, e as capturas e o trailer são o jogo rodando, com o jogador automático. Nada aqui vai para o jogo exportado.

- **Capas, biblioteca e ícones:** `python3 arte-fonte/loja.py <saída> [en] [sem-texto]`. Jota escolheu a família na praia, com o título em inglês em todas as línguas. Precisa de Pillow, NumPy e do comando `google-chrome`. O nome do jogo em cada língua fica em `NOMES`; `logo_ate` acha o maior tamanho que cabe. `pecas(idioma, 'rosto')` e `pecas(idioma, 'balanco')` são as outras duas direções mostradas a Jota.
- **Capturas:** `<godot> --path . --rendering-driver opengl3 --resolution 1920x1080 --write-movie <pasta>/<cena>.avi --fixed-fps 60 -s res://ferramentas/loja/captura.gd -- --demo --cena=<cena> --dura=15 > <pasta>/<cena>.txt`. O texto guarda as linhas `MARCA`, com o quadro de cada compasso; o trailer corta por elas. A janela tem de ter 1920x1080 em `project.godot` (use uma cópia do projeto) e o save fica isolado com `XDG_DATA_HOME`. `gravar.txt` traz as opções de cada cena, e `--idioma=en` troca a língua (precisa da localização no jogo).
- **Trailer:** `python3 ferramentas/loja/trailer.py <capturas em inglês> <saída> [--provas]`. É um só, em inglês, para todas as línguas, abre com o laço vermelho no preto, não tem frases e termina com Clara em azul e o laço vermelho (decisões de Jota). O roteiro e a mistura da música estão no começo do arquivo. Todo corte cai na batida.
- **Imagens da loja e vídeos curtos:** `python3 ferramentas/loja/recortes.py <capturas> <saída> <idioma>`. Tira as fotos, os dois vídeos de "Sobre este jogo" (MP4 e GIF, cada um abaixo de 5 MB) e a miniatura do trailer. Os quadros escolhidos estão no começo do arquivo.

O que mostrar: só os três primeiros quadros, sem cartas, sem nome de pista e sem os upgrades e manchas de depois. Jota não quer que a loja conte o que se descobre jogando.
