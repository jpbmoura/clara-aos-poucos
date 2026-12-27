#!/bin/sh
# Confere o jogo antes de entregar. Uso: conferir.sh <godot> [rapido|completo|exportar] [--gravar]
#   rapido    importa, passa o gdlint e roda os testes de save, de textos, dos idiomas, de upgrades, de regras, das telas, de música, da demo, do diário, do código de teste e das conquistas (alguns segundos)
#   completo  o mesmo, mais quatro partidas inteiras simuladas (hoje, uns vinte e cinco minutos), comparadas com testes/referencia
#   exportar  o completo, mais as versões de Windows, macOS e web, e a demo, em saida/
#   --gravar  troca a referência pelas partidas de agora; use só quando a mudança de ritmo é a intenção
# Nada disto toca no progresso salvo do jogador.
cd "$(dirname "$0")/.." || exit 1
G=${1:?diga onde está o Godot}; NIVEL=${2:-completo}; GRAVAR=$3
T=$(mktemp -d); mkdir -p "$T/dados/godot" "$T/config"; ruim=0
diz() { if [ "$1" -eq 0 ]; then echo "OK      $2"; else echo "FALHOU  $2"; ruim=1; fi; }
# HOME isola o save no macOS; as outras duas, no Linux
sozinho() { HOME="$T" XDG_DATA_HOME="$T/dados" XDG_CONFIG_HOME="$T/config" "$@"; }

"$G" --headless --import --path . > "$T/importar" 2>&1; r=$?
grep -E "ERROR|WARNING" "$T/importar" && r=1
diz $r "projeto importa sem erros"
if command -v gdlint >/dev/null; then
  gdlint scripts testes > "$T/gdlint" 2>&1; r=$?
  [ $r -ne 0 ] && grep Error "$T/gdlint"
  diz $r "gdlint não acha descuido no código"
else echo "PULADO  gdlint não está instalado (pip install gdtoolkit)"; fi
for t in save textos idiomas upgrades regras telas musica demo diario codigo conquistas; do
  sozinho "$G" --headless --fixed-fps 30 --path . -s "res://testes/teste_$t.gd" > "$T/$t" 2>&1; r=$?
  grep -E "FALHOU|SCRIPT ERROR|Parse Error" "$T/$t" && r=1
  diz $r "teste de $t"
done
if [ "$NIVEL" != rapido ]; then
  sozinho sh ferramentas/simular.sh "$G" "$T/sim" > "$T/resumo" 2>&1
  telas=$(grep -c '"id"' dados/quadros.json)
  for f in "$T"/sim/*.txt; do
    n=$(basename "$f" .txt)
    grep -q "^VENCEU tela=$telas " "$f" && ! grep -q "SCRIPT ERROR" "$f"
    diz $? "partida $n chega ao fim: $(grep '^VENCEU' "$f" | tail -1 | grep -o ' min=[0-9.]*')"
    if [ "$GRAVAR" = --gravar ]; then cp "$f" testes/referencia/
    elif cmp -s "$f" "testes/referencia/$n.txt"; then echo "        igual à referência"
    else echo "        DIFERENTE da referência: $(grep '^VENCEU' "testes/referencia/$n.txt" 2>/dev/null | tail -1 | grep -o ' min=[0-9.]*')"; fi
  done
fi
if [ "$NIVEL" = exportar ]; then
  for p in "Windows windows/Clara-aos-Poucos.exe" "macOS macos/Clara-aos-Poucos.zip" "Web web/index.html"; do
    a="saida/${p#* }"; mkdir -p "$(dirname "$a")"
    "$G" --headless --path . --export-release "${p% *}" "$a" > "$T/exp" 2>&1; r=$?
    grep -E "ERROR" "$T/exp" | head -5
    [ -s "$a" ] || r=1
    diz $r "exporta ${p% *}: $(du -h "$a" 2>/dev/null | cut -f1)"
  done
  python3 ferramentas/exportar_demo.py "$G" || ruim=1
fi
echo "relatórios em $T"
exit $ruim
