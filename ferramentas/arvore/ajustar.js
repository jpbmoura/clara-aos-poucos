// node ajustar.js [grava]: acha preços (renda), vida das manchas e dureza da sujeira, e mede o ritmo.
const fs = require('fs'), vm = require('vm'), path = require('path'), dir = __dirname;
const c = vm.createContext({ Math, console });
vm.runInContext(fs.readFileSync(path.join(dir, 'dados.js'), 'utf8') + fs.readFileSync(path.join(dir, 'economia.js'), 'utf8') +
  '\nPRECOS={renda:[125],vida:[2.4],crosta:[1]};for(let i=1;i<10;i++){PRECOS.renda.push(1e30);PRECOS.vida.push(1);PRECOS.crosta.push(1)}', c);
vm.runInContext(`function ajuste(){
 for(let k=0;k<10;k++){
  const base=()=>ecoJogar(k,1).e;
  const e0=base(), s=ecoStats(e0.niveis);
  if(k>0){ PRECOS.vida[k]=ECO.dano*s.d/(ECO.folga[k]*ECO.manchas*s.n);
   PRECOS.renda[k]=ECO.folga[k]*ECO.manchas*s.n*s.t*ECO.pixel*ECO.valor[k]*s.g; }
  else { PRECOS.vida[0]=ECO.dano/(ECO.folga[0]*ECO.manchas); PRECOS.renda[0]=ECO.folga[0]*ECO.manchas*26*ECO.pixel }
  let a=.05,b=400;
  for(let i=0;i<34;i++){ PRECOS.crosta[k]=Math.sqrt(a*b); const m=ecoJogar(k+1,1).marcas, t=m[k].min-(k?m[k-1].min:0);
   if(t<ECO.meta[k]*QUADROS[k].telas) a=PRECOS.crosta[k]; else b=PRECOS.crosta[k]; }
 }
 for(const n of ['renda','vida','crosta']) PRECOS[n]=PRECOS[n].map(x=>+x.toPrecision(3));
}`, c);
vm.runInContext('ajuste()', c);
const P = c.PRECOS, tot = c.ARVORE.reduce((a, u) => a + u.max, 0);
console.log(JSON.stringify(P));
console.log(c.ARVORE.length, 'potes', tot, 'níveis', c.ARVORE.filter(u => u.max === 1).length, 'de nível único');
const MED = {};
for (const [nome, mao] of [['típico', 1], ['lento', .7], ['rápido', 1.4]]) {
  c.log = []; c.mao = mao;
  const r = vm.runInContext('ecoJogar(10,mao,log,true)', c), log = c.log, fim = r.e.tempo / 60;
  const t = [...new Set(log.map(x => x[0]))], g = [t[0], ...t.slice(1).map((x, i) => x - t[i]), fim - t[t.length - 1]].sort((a, b) => b - a);
  const comp = log.length;
  console.log(`\n${nome}: ${(fim / 60).toFixed(2)} h, ${r.e.runs} runs, ${comp} níveis comprados, esperas ${g.slice(0, 4).map(x => x.toFixed(1))}, mediana ${g[g.length >> 1].toFixed(1)}, última ${(fim - t[t.length - 1]).toFixed(1)} min antes do fim, sobra anil ${r.e.anil}`);
  let ant = 0, ar = 0; const lin = [];
  r.marcas.forEach((m, k) => { const l = log.filter(x => x[2] === k); const novos = new Set(l.map(x => x[1]).filter(id => log.find(y => y[1] === id)[2] === k)).size;
    lin.push({ q: k + 1, min: +(m.min - ant).toFixed(1), runs: m.runs - ar, compras: l.length, novos }); ant = m.min; ar = m.runs; });
  console.log(lin.map(x => `  q${x.q} ${x.min} min ${x.runs} runs ${x.compras} compras ${x.novos} potes novos`).join('\n'));
  const cheios = c.ARVORE.filter(u => (r.e.niveis[u.id] || 0) >= u.max).length, nunca = c.ARVORE.filter(u => !r.e.niveis[u.id]).map(u => u.id);
  console.log('  cheios', cheios, 'nunca', nunca.join(' '));
  if (nome === 'típico') console.log('  stats', JSON.stringify(c.ecoStats(r.e.niveis)), 'anil gasto', c.ARVORE.filter(u=>u.moeda==='anil').reduce((a,u)=>{for(let i=0;i<(r.e.niveis[u.id]||0);i++)a+=c.ecoCusto(u,i);return a},0));
  MED[nome] = { horas: +(fim / 60).toFixed(1), runs: r.e.runs, compras: comp, espera: +g[0].toFixed(1), quadros: lin };
}
if (process.argv[2] === 'grava') fs.writeFileSync(path.join(dir, 'precos.js'), '// Gerado por "node ajustar.js grava". Não editar à mão.\nvar PRECOS = ' + JSON.stringify(P) + ';\nvar MEDIDO = ' + JSON.stringify(MED) + ';\n');
