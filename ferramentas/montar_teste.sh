#!/bin/sh
# Monta a versão que vai para quem testa: um .zip com o jogo para Windows, o LEIA-ME e a medição de desempenho.
# Uso: montar_teste.sh <godot> <número do teste>      Sai em saida/. Pede os modelos de exportação do 4.8.
cd "$(dirname "$0")/.." || exit 1
G=${1:?diga onde está o Godot}; N=${2:?diga o número do teste}
NOME="Clara-aos-Poucos-teste-$N"; P="saida/$NOME"
[ -e "$P" ] && { echo "$P já existe: apague ou use outro número"; exit 1; }
mkdir -p "$P"
"$G" --headless --import --path . > /dev/null 2>&1
"$G" --headless --path . --export-release "Windows (teste)" "$P/Clara-aos-Poucos.exe" 2>&1 | grep ERROR
[ -s "$P/Clara-aos-Poucos.exe" ] || { echo "FALHOU  a exportação"; exit 1; }
SUJO=$(git status --porcelain | grep -q . && echo ", com mudanças fora do commit")
echo "teste $N ($(git rev-parse --short HEAD)$SUJO)" > "$P/versao.txt"
# o Bloco de Notas pede fim de linha do Windows, e a marca no começo garante os acentos
{ printf '\357\273\277'; sed 's/$/\r/' ferramentas/teste/LEIA-ME.txt; } > "$P/LEIA-ME.txt"
printf '@echo off\r\nstart "" "%%~dp0Clara-aos-Poucos.exe" -- --demo --medir\r\n' > "$P/Medir desempenho.bat"
(cd saida && rm -f "$NOME.zip" && zip -q -r "$NOME.zip" "$NOME") || exit 1
echo "OK      saida/$NOME.zip, $(du -h "saida/$NOME.zip" | cut -f1)"
