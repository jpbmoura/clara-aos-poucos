"""Faz o ícone do jogo a partir do ícone da loja (512x512, 64 blocos de lado, saído de loja.py).

Uso: python3 arte-fonte/icone.py <imagem de 512x512>
Nos tamanhos pequenos a moldura clara sai, para sobrar mais lugar para o rosto.
"""
import sys
from pathlib import Path
from PIL import Image

ARTE = Path(__file__).resolve().parent.parent / "arte"
BLOCOS, MOLDURA = 64, 3

grade = Image.open(sys.argv[1]).convert("RGBA").resize((BLOCOS, BLOCOS), Image.NEAREST)
rosto = grade.crop((MOLDURA, MOLDURA, BLOCOS - MOLDURA, BLOCOS - MOLDURA))


def lado(n):
    if n >= BLOCOS:
        return grade.resize((n, n), Image.NEAREST)
    return rosto.resize((n, n), Image.LANCZOS)


tamanhos = [16, 24, 32, 48, 64, 128, 256]
lado(256).save(ARTE / "icone.png")
lado(256).save(ARTE / "icone.ico", sizes=[(n, n) for n in tamanhos], append_images=[lado(n) for n in tamanhos[:-1]])
