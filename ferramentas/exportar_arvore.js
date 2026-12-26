// Gera dados/arvore.json a partir da árvore aprovada. Uso: node exportar_arvore.js <pasta arvore-upgrades>
const fs = require('fs'), path = require('path'), dir = process.argv[2];
const ler = n => fs.readFileSync(path.join(dir, n), 'utf8');
const { QUADROS, RAMOS, ARVORE, PRECOS } = new Function(ler('dados.js') + ler('precos.js') + ';return {QUADROS,RAMOS,ARVORE,PRECOS}')();
// Jota pediu números na casa dos trilhões no fim do jogo. Todo preço em pigmento passa pela mesma curva: 30 continua 30,
// e quanto maior, mais ele cresce. O campo `valor` dos quadros sobe pela mesma curva, e assim o ritmo quase não muda.
const CURVA = 1.42, FIXO = 30;
const preco = c => +(FIXO * Math.pow(c / FIXO, CURVA)).toPrecision(6);
const upgrades = ARVORE.map(u => ({
  id: u.id, nome: u.nome, ramo: RAMOS[u.ramo].nome, texto: u.texto, x: u.x, y: u.y, pai: u.pai, moeda: u.moeda, max: u.max, faixa: u.faixa, trava: u.trava,
  custo: u.moeda === 'pixels' ? preco(u.rel * PRECOS.renda[u.faixa - 1]) : u.moeda === 'anil' ? u.rel : 1, cresce: u.moeda === 'tinta' ? 1 : u.moeda === 'pixels' ? +Math.pow(u.cresce, CURVA).toFixed(3) : u.cresce,
  modo: { x: 'vezes', '^': 'degraus' }[u.v[0]] || 'soma', base: u.v[1], passo: u.v[2], ...(u.v[4] ? { aumenta: u.v[4] } : {}), ...(u.v[5] ? { cem: u.v[5] } : {}), unidade: u.v[3] || '', peso: u.s, icone: u.icone
}));
const tintas = QUADROS.map(q => ({ quadro: q.nome, nome: q.tinta, cor: q.cor }));
const ramos = Object.values(RAMOS);
const linhas = l => l.map(x => '  ' + JSON.stringify(x)).join(',\n');
fs.writeFileSync(path.join(__dirname, '../dados/arvore.json'), `{\n "tintas": [\n${linhas(tintas)}\n ],\n "ramos": [\n${linhas(ramos)}\n ],\n "upgrades": [\n${linhas(upgrades)}\n ]\n}\n`);
