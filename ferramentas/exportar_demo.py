"""Exporta a demo para Windows e navegador, sem levar junto o resto do jogo.

Uso: python3 ferramentas/exportar_demo.py <godot> [pasta de saída]

Monta uma cópia do projeto só com o que a demo usa: as cartas, as pinturas e a música dos quadros seguintes, a carta final
e o desenho de Clara não podem estar no arquivo, porque quem abre o pacote do jogo leria o fim da história.
"""
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
FORA = ("ferramentas/", "testes/", "arte-fonte/", ".claude/")
SEGREDOS = ("arte/desenho_clara.png", "arte/atelie3_verdadeira.png")   # as telas os abrem ao nascer: viram outra imagem


def ler(p):
    return json.loads(p.read_text(encoding="utf-8"))


def gravar(p, d):
    p.write_text(json.dumps(d, ensure_ascii=False, indent="\t"), encoding="utf-8")


def copiar(destino):
    lista = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "-z"], cwd=RAIZ, capture_output=True, check=True)
    for nome in lista.stdout.decode().split("\0"):
        if nome and not nome.startswith(FORA) and (RAIZ / nome).is_file():
            (destino / nome).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(RAIZ / nome, destino / nome)


def cortar(p):
    """Tira da cópia o que vem depois da demo. Devolve uma carta que tem de estar no pacote e as que não podem."""
    ultimo = ler(p / "dados/demo.json")["ultimo_quadro"]
    q = ler(p / "dados/quadros.json")
    ficam = [x for x in q["quadros"] if x["quadro"] <= ultimo]
    saem = [x for x in q["quadros"] if x["quadro"] > ultimo]
    proibido = cartas(saem) + ler(p / "dados/final.json")["carta"]
    q["quadros"], q["atalhos"] = ficam, {}
    gravar(p / "dados/quadros.json", q)
    final = ler(p / "dados/final.json")
    final["carta"] = []
    gravar(p / "dados/final.json", final)
    ids = {x["id"] for x in ficam}
    for arq in (p / "dados/idiomas").glob("*.json"):
        d = ler(arq)
        proibido += cartas(t for i, t in d["quadros"].items() if i not in ids) + d["final"]
        d["quadros"] = {i: t for i, t in d["quadros"].items() if i in ids}
        d["final"] = []
        gravar(arq, d)
    for x in saem:
        for lado in ("verdadeira", "falsa"):
            alvo = p / x[lado].removeprefix("res://")
            if alvo.relative_to(p).as_posix() not in SEGREDOS:
                apagar(alvo)
    for s in SEGREDOS:
        shutil.copyfile(p / "arte/mesa.png", p / s)
    musica = ler(p / "dados/musica.json")
    temas = {t for x in ficam for t in x["temas"]} | {"choro"}
    usadas = {c for t in temas for c in musica[t]["camadas"].values()}
    for t in set(musica) - temas:
        for c in musica.pop(t)["camadas"].values():
            if c not in usadas:
                apagar(p / c.removeprefix("res://"))
    gravar(p / "dados/musica.json", musica)
    for n in range(ultimo + 1, 11):
        apagar(p / f"arte/manchas/no_{n}.png")
    return ficam[0]["carta"], proibido


def cartas(telas):
    return [t[c] for t in telas for c in ("carta", "carta_metade") if t.get(c)]


def apagar(arq):
    for a in (arq, arq.with_name(arq.name + ".import")):
        a.unlink(missing_ok=True)


def godot(g, p, *args):
    r = subprocess.run([g, "--headless", "--path", str(p), *args], capture_output=True, text=True)
    ruins = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l]
    if r.returncode or ruins:
        sys.exit("FALHOU  godot " + " ".join(args) + "\n" + "\n".join(ruins[:8]))


def main():
    g = os.path.abspath(sys.argv[1])
    saida = Path(sys.argv[2] if len(sys.argv) > 2 else RAIZ / "saida").resolve()
    if not ler(RAIZ / "dados/demo.json")["pagina"]:
        print("AVISO   dados/demo.json está sem o endereço da página: o botão do fim volta ao menu")
    with tempfile.TemporaryDirectory() as t:
        p = Path(t)
        copiar(p)
        permitida, proibido = cortar(p)
        godot(g, p, "--import")
        for nome, pasta, arq in (("Demo Windows", "demo-windows", "Clara-aos-Poucos-Demo.exe"), ("Demo Web", "demo-web", "index.html")):
            alvo = saida / pasta
            alvo.mkdir(parents=True, exist_ok=True)
            godot(g, p, "--export-release", nome, str(alvo / arq))
            conferir(alvo / (arq if arq.endswith(".exe") else "index.pck"), permitida, proibido)


def conferir(pacote, permitida, proibido):
    dados = pacote.read_bytes()
    if not aparece(permitida, dados):           # sem isto, um pacote ilegível passaria por limpo
        sys.exit(f"FALHOU  {pacote.name}: não deu para ler os textos do pacote")
    for f in proibido:
        if aparece(f, dados):
            sys.exit(f"FALHOU  {pacote.name} leva um texto de depois da demo: {f[:40]}")
    print(f"OK      {pacote.name}: {len(dados) / 1e6:.0f} MB, sem os {len(proibido)} textos de depois da demo")


def aparece(texto, dados):
    """Procura o maior trecho sem aspas nem quebra de linha, que o JSON escreve de outro jeito."""
    return max(texto.replace("\n", '"').split('"'), key=len).encode() in dados


main()
