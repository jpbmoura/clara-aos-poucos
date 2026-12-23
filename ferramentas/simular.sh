#!/bin/sh
# Joga o protótipo inteiro sem tela, várias vezes ao mesmo tempo. Uso: simular.sh <godot> [pasta] [opções extras do jogo]
cd "$(dirname "$0")/.." || exit 1
G=$1; S=${2:-/tmp/sim_arvore}; shift 2; mkdir -p "$S"; rm -f "$S"/*.txt
for c in "1.0 7" "1.0 8" "1.6 9" "0.6 10"; do
  set -- "$@"; h=${c% *}; s=${c#* }
  timeout 280 "$G" --headless --path . --fixed-fps 30 -- --sim --hab=$h --semente=$s "$@" 2>&1 | grep -aE "^RUN|^VENCEU|SCRIPT ERROR|at:" > "$S/$h-$s.txt" &
done
wait
for f in "$S"/*.txt; do echo "== $f"; grep -hE "VENCEU|SCRIPT" "$f" | cut -c1-110; done
