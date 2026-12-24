"""Depois de exportar a predefinição Web, monta a pasta da página: troca index.pck por dados.txt (base64).
Uso: preparar_pagina.py <destino> [pasta exportada, por padrão saida/web; a da demo é saida/demo-web]"""
import base64, shutil, sys
from pathlib import Path
orig = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parent.parent / "saida" / "web"
dest = Path(sys.argv[1]); dest.mkdir(parents=True, exist_ok=True)
for n in ("index.html", "index.js", "index.wasm", "index.audio.worklet.js", "index.audio.position.worklet.js", "index.icon.png", "index.apple-touch-icon.png"):
    shutil.copy(orig / n, dest / n)
(dest / "dados.txt").write_bytes(base64.b64encode((orig / "index.pck").read_bytes()))
