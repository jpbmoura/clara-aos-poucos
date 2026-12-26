---
name: balancear-arvore
description: Ajusta preços, dureza e ritmo da árvore de upgrades de Clara, aos Poucos, medindo com o modelo e com o jogador automático. Use quando uma tela estiver curta ou longa demais, ao criar um quadro ou ao mudar um upgrade.
---

# Balancear a árvore

A árvore (85 potes: os aprovados, os dois de força que Jota pediu depois, `braco` e `corpo`, e os dois de limpeza, `enxague` e `enxurrada`) é dele. Mudar potes, efeitos ou preços pede a aprovação dele; **dureza da sujeira, vida do nó e valor do pixel, não**. Comece por estes.

Regra dele: todo pote precisa fazer sentido até o fim do jogo. Nada de pote que só serve em alguns quadros, nem que pareça servir só neles. Por isso a antiga Maré virou Tambor (os ids `mare`, `cheia`, `ressaca` e `sal` ficaram, por causa do save).

1. **Meça antes.** `sh ferramentas/conferir.sh <godot> completo`. Referência dos quadros 1 a 3: 28 a 34 minutos no total; O Batizado: 18 a 24; O Quintal: 25 a 31; A Escola: 23 a 28; O Baile: 22 a 23; A Estação: 19 a 20; O Colo: 18 a 21; O Ateliê: 19 a 20. A Bagagem fica depois da Via dupla de propósito: aberta mais cedo, ela encurta O Ateliê para 13 minutos. Com a árvore cheia, uma parte dos quadros 8 a 10 leva de 20 s a 1 min. A coluna `luta=` é o tempo somado contra o nó. Por tela, compare com `testes/referencia`.
2. **Ajuste em `dados/quadros.json`**, um número por vez:

   | Sintoma | Mexa em |
   |---|---|
   | acaba em poucas runs | `adere` (sujeira resiste mais) |
   | manchas morrem no primeiro golpe, ou nunca | `dureza` |
   | nó cai rápido demais, ou trava | `vida_no` |
   | sobra ou falta dinheiro | `valor` |

3. **Meça de novo.** Em cada linha `RUN` há `tela`, `limpo`, `onda`, `dur` (segundos), `ganho`, `no` (vida que restou) e `compras`. Em `VENCEU`, `runs` e `min`. Procure 9 a 15 runs por tela e compra em quase todo intervalo. Olhe as quatro partidas: 0.6 é mão lenta, 1.6 é rápida.
4. **Upgrades e preços**, com o sim de Jota: edite `ferramentas/arvore/dados.js` (potes) ou `economia.js` (modelo), rode `node ferramentas/arvore/ajustar.js` para ver o ritmo dos dez quadros e `... ajustar.js grava` para fixar os preços. Depois `node ferramentas/exportar_arvore.js ferramentas/arvore`. Nunca edite `dados/arvore.json` nem `precos.js` à mão.
5. **Efeito novo** só funciona se o código o lê com `prog.efeito("<id>")`. As ferramentas das tintas (vela, pêndulo, giz, par, trilho, cantiga, obra) ficam em `scripts/ferramentas.gd`. Todo pote tem código e um caso em `testes/teste_upgrades.gd`; escreva o caso junto com o efeito. O ritmo dos potes do quadro 4 em diante ainda não foi medido em tela própria: meça ao criar cada quadro.
6. **Feche** com `sh ferramentas/conferir.sh <godot> completo --gravar` e diga os minutos de antes e depois.

O jogador automático não se cansa nem se distrai. Ele serve para comparar versões, não para dizer se está divertido.

**Beco sem saída.** Se `dureza` sobe rápido demais entre quadros, quem comprou menos não estoura nada, ganha 0 pixels por run e não sai do lugar. Procure `ganho=0` nas linhas RUN. Para alongar uma tela, prefira subir `adere` (cada estouro limpa menos) a subir `dureza`.
