"""Gera as duas planilhas que o painel da Steam importa: as conquistas e os textos delas em cada língua.
Uso: python3 ferramentas/conquistas_steam.py <pasta de saída> [AppID]. Os ícones saem de arte-fonte/conquistas.py. Ver ferramentas/steam.md."""
import csv
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
# coluna da Steam: arquivo do jogo. O espanhol do jogo é um só e vale para as duas colunas
LINGUAS = {'english': 'en', 'brazilian': None, 'spanish': 'es', 'latam': 'es', 'schinese': 'zh'}
le = lambda nome: json.loads((RAIZ / 'dados' / nome).read_text(encoding='utf-8'))


def textos(c, base, lingua):
    """Nome e descrição de uma conquista. As de quadro levam o nome do quadro."""
    t = le(f'idiomas/{lingua}.json') if lingua else base
    if c['quando'] != 'quadro':
        d = t['conquistas'][c['id']] if lingua else c
        return d['nome'], d['texto']
    n = int(c['valor'])
    nome = t['nomes'][n - 1] if lingua else next(q['nome'] for q in le('quadros.json')['quadros'] if q['quadro'] == n)
    return nome, t['conquista_quadro'].replace('{}', nome)


def grava(arquivo, linhas):
    with open(arquivo, 'w', newline='', encoding='utf-8') as f:
        csv.writer(f).writerows(linhas)
    print(arquivo)


if __name__ == '__main__':
    saida, base = Path(sys.argv[1]), le('steam.json')
    appid = sys.argv[2] if len(sys.argv) > 2 else base['app_id'] or 'APPID'
    saida.mkdir(parents=True, exist_ok=True)
    defs = [['api_name', 'setid', 'permission', 'spoiler', 'archived', 'progress_stat_name', 'progress_stat_min', 'progress_stat_max']]
    loc = [['api_name', 'field', *LINGUAS]]
    for c in base['conquistas']:
        defs.append([c['id'], '', 'Client', 'true' if c.get('oculta') else 'false', 'false', '', '', ''])
        pares = [textos(c, base, l) for l in LINGUAS.values()]
        loc += [[c['id'], 'name', *(p[0] for p in pares)], [c['id'], 'description', *(p[1] for p in pares)]]
    grava(saida / f'{appid}-achievements-definitions.csv', defs)
    grava(saida / f'{appid}-achievements-localization.csv', loc)
