#!/bin/sh
# Joga o jogo inteiro sem tela, com quatro jogadores automáticos ao mesmo tempo.
# Uso: simular.sh <godot> [pasta] [opções extras do jogo]. Mesma semente e mesmo código dão sempre as mesmas linhas.
cd "$(dirname "$0")/.." || exit 1
G=${1:?diga onde está o Godot}; shift
S=${1:-/tmp/simulacao}; [ $# -gt 0 ] && shift
mkdir -p "$S"
# o macOS não traz o comando timeout
if command -v timeout >/dev/null; then limite() { timeout "$@"; }
else limite() { perl -e 'alarm shift; exec @ARGV' "$@"; }; fi
for c in "1.0 7" "1.0 8" "1.6 9" "0.6 10"; do
  h=${c% *}; s=${c#* }
  { limite 1800 "$G" --headless --path . --fixed-fps 30 -- --sim --hab="$h" --semente="$s" "$@" 2>&1 \
      | grep -aE -A1 "^RUN|^VENCEU|SCRIPT ERROR" | grep -aE "^RUN|^VENCEU|SCRIPT ERROR|res://"; } > "$S/$h-$s.txt" &
done
wait
for f in "$S"/1.0-7.txt "$S"/1.0-8.txt "$S"/1.6-9.txt "$S"/0.6-10.txt; do echo "== $f"; grep -hE "VENCEU|SCRIPT|res://" "$f" | cut -c1-110; done
