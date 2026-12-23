// Economia da campanha, usada pela página e pela simulação (node economia.js ajusta os números).
// É um modelo: calcula runs, pixels e ritmo de compra. Não prova diversão nem mede desvio.
var ECO = {
  blocos: 5184 * .92, pausa: 14, chefe: 14, manchas: 1.7, dano: 1.35, pixel: 5.5,
  valor: [1, 1.8].concat([1, 2, 3, 4, 5, 6, 7, 8].map(function (k) { return 1.8 * Math.pow(1.3, k); })),
  meta: [5, 7, 7, 9, 9.5, 10, 10.5, 10.5, 11, 11],       // minutos por tela que a dureza persegue
  folga: [.62, .6, .6, .6, .6, .6, .6, .6, .6, .6]       // parte das manchas que o jogador vence ao chegar no quadro
};
function ecoCusto(u, n) {
  if (u.moeda === 'tinta') return 1;
  if (u.moeda === 'anil') return Math.round(u.rel * Math.pow(u.cresce, n));
  var c = u.rel * PRECOS.renda[u.faixa - 1] * Math.pow(u.cresce, n);
  var casa = Math.pow(10, Math.max(0, Math.floor(Math.log10(c)) - 1));
  return Math.max(1, Math.round(c / casa) * casa);
}
function ecoNovo() {
  return { niveis: {}, pixels: 0, anil: 0, tintas: 0, quadro: 0, tela: 0, limpo: 0, tempo: 0, runs: 0, onda: 0 };
}
function ecoStats(niveis, mao) {
  var s = { d: mao || 1, t: 26, g: 1, n: 1, l: 30, a: 1, m: 1, b: 1 };
  ARVORE.forEach(function (u) {
    var n = niveis[u.id] || 0, k = u.s[0], p = u.s[1];
    if (!n || k === '-') return;
    if (k === 't' || k === 'l' || k === 'a' || k === 'm') s[k] += p * n; else s[k] *= Math.pow(p, n);
  });
  return s;
}
function ecoVisivel(e, u) {                    // o pote já apareceu na bancada?
  if (u.moeda === 'tinta') return e.quadro + 1 >= u.faixa;
  return !u.pai || (e.niveis[u.pai] || 0) > 0;
}
function ecoAberto(e, u) {                     // e já pode ser comprado?
  if (!ecoVisivel(e, u) || u.id === 'fita') return false;
  return !u.trava || (e.niveis[u.pai] || 0) >= POR_ID[u.pai].max;
}
function ecoPode(e, u) {
  var n = e.niveis[u.id] || 0;
  if (!ecoAberto(e, u) || n >= u.max) return false;
  return (u.moeda === 'pixels' ? e.pixels : u.moeda === 'anil' ? e.anil : e.tintas) >= ecoCusto(u, n);
}
function ecoComprar(e, u) {
  if (!ecoPode(e, u)) return false;
  var n = e.niveis[u.id] || 0, c = ecoCusto(u, n);
  if (u.moeda === 'pixels') e.pixels -= c; else if (u.moeda === 'anil') e.anil -= c; else e.tintas -= c;
  e.niveis[u.id] = n + 1;
  return true;
}
function ecoRun(e, mao) {                      // uma run no quadro atual
  if (e.quadro >= 10) return null;
  var k = e.quadro, s = ecoStats(e.niveis, mao), nasce = ECO.manchas * s.n;
  var mata = Math.min(nasce, ECO.dano * s.d / PRECOS.vida[k]), limpa = s.l / PRECOS.crosta[k];
  var falta = ECO.blocos - e.limpo, dur = Math.min(s.t, falta / (mata * limpa)), mortas = mata * dur;
  var ondas = Math.max(1, Math.floor(dur / 7)), r = { quadro: k, tela: e.tela, seg: dur, manchas: Math.round(mortas), ondas: ondas };
  r.pixels = Math.round(mortas * ECO.pixel * ECO.valor[k] * s.g);
  r.anil = Math.floor((e.onda + ondas) / 3 * s.m) - Math.floor(e.onda / 3 * s.m);
  r.anil *= s.a;
  e.onda += ondas; e.limpo += mortas * limpa; e.pixels += r.pixels; e.anil += r.anil; e.runs++; e.tempo += dur + ECO.pausa;
  if (e.limpo >= ECO.blocos - 1) {
    e.limpo = 0; e.tela++; r.telaPronta = true;
    if (e.tela >= QUADROS[k].telas) {
      e.tempo += ECO.chefe / Math.max(.4, Math.min(1, s.b / Math.pow(1.12, k)));
      e.tela = 0; e.quadro++; e.tintas++; r.quadroPronto = true;
    }
  }
  r.limpo = r.telaPronta ? 1 : e.limpo / ECO.blocos;
  return r;
}
function ecoValor(e, u, s) {                   // quanto o próximo nível ajuda, para o comprador automático
  var k = u.s[0], p = u.s[1], q = Math.min(e.quadro, 9);
  var cobre = ECO.dano * s.d / PRECOS.vida[q] / (ECO.manchas * s.n);
  if (k === 'd') return (p - 1) * (cobre < 1 ? 1 : .35);
  if (k === 'n') return (p - 1) * (cobre < 1 ? .3 : 1);
  if (k === 'g') return (p - 1) * .9;
  if (k === 'b') return .05;
  if (k === 'a' || k === 'm') return .35;
  return p / s[k];
}
function ecoComprarTudo(e, log) {              // compra como um jogador atento: o melhor primeiro, e o que for troco
  for (var volta = 0; volta < 400; volta++) {
    var s = ecoStats(e.niveis), melhor = {}, fez = false;
    ARVORE.forEach(function (u) {
      if (!ecoAberto(e, u) || (e.niveis[u.id] || 0) >= u.max) return;
      var c = ecoCusto(u, e.niveis[u.id] || 0), v = ecoValor(e, u, s) / c, m = melhor[u.moeda];
      if (!m || v > m.v) melhor[u.moeda] = { u: u, v: v };
      if (u.moeda === 'pixels' && c < e.pixels * .2 && (!melhor.troco || v > melhor.troco.v)) melhor.troco = { u: u, v: v };
    });
    ['tinta', 'anil', 'pixels', 'troco'].forEach(function (m) {
      if (!fez && melhor[m] && ecoComprar(e, melhor[m].u)) { fez = true; if (log) log.push([e.tempo / 60, melhor[m].u.id, e.quadro]); }
    });
    if (!fez) return;
  }
}
function ecoJogar(ate, mao, log, fim) {        // joga até o começo do quadro "ate" (0 a 10)
  var e = ecoNovo(), marcas = [];
  while (e.quadro < ate && e.runs < 3000) {
    var r = ecoRun(e, mao);
    if (r.quadroPronto) marcas.push({ q: r.quadro, min: e.tempo / 60, runs: e.runs });
    if (e.quadro < ate || !fim) ecoComprarTudo(e, log);
  }
  return { e: e, marcas: marcas };
}
