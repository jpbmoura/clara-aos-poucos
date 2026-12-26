---
name: nova-mancha
description: Cria ou altera um tipo de mancha (inimigo) de Clara, aos Poucos, em arquivo próprio e com números nos dados. Use ao implementar a mancha nova de cada quadro ou o nó de um quadro.
---

# Nova mancha

1. **Arquivo.** `scripts/manchas/<tipo>.gd`, começando com `extends Mancha`. O nome do arquivo é o nome do tipo nos dados. Escreva só o que muda em relação a `scripts/manchas/mancha.gd`, que tem a lista completa de campos e funções:
   - `_init()`: cor e bandeiras (`fere`, `inimiga`, `ocupa`, `empilha`, `firme`, `anel`, `validade`).
   - `mover(dt, dir, dist)`: muda a velocidade `v`; o campo cuida de borda, empurrão e água.
   - `compasso(tempo)`: age na batida, de 0 a 3. Aqui a mancha precisa conferir sozinha se está `molhada` ou em `encalhe`.
   - `ao_nascer()`: nasce a outra ponta, nas ligadas por fio (`par`, `esticar`). `cede()`: devolva false para ela não estourar ainda (`caida`). Exemplo: `gemea.gd`.
   - `pino` e `balancar(corda, abre, batidas, dt)`: presa por uma corda e no tempo da música. `onde_bater()`: onde o jogador automático a espera. Exemplo: `balanco.gd`.
   - `ao_estourar(elo)`, `ao_tocar()`, `sofrer(dano)`, `angulo()`.
2. **Acesso ao resto** por `campo`: `campo.alvo` (cursor), `campo.lista`, `campo.criar(tipo, p)`, `campo.ferir(m, dano, elo)`, `campo.raio(de, para)`, `campo.mare`. Repasse o `elo` que recebeu, senão a corrente não tem fim. Percorra `campo.lista.duplicate()` se for criar ou ferir no caminho.
3. **Números** em `dados/ondas.json`, em `tipos.<tipo>`: `meia`, `vida`, `veloz`, `valor`, `limpa`.
4. **Quando aparece.** Uma linha em `sorteio` (`tipo`, `desde` qual onda, `ate` qual número sorteado de 0 a 1) e o tipo no campo `manchas` das telas certas. Vale a primeira linha que servir, então `ate` é acumulado: uma linha nova entre 0,16 e 0,34 encolhe a seguinte. Se ela vem com a água, também em `sorteio_mare`.
5. **Regras do jogo.** Toda investida é anunciada antes (preencha `mira`) e cai na batida. O jogador só move o mouse: tem de existir um lugar seguro. Visual de tinta viva, sem rosto.
6. **Desenho.** Uma folha em `arte/manchas/<tipo>.png`, feita por `arte-fonte/manchas.py`: acrescente o tipo em `T` (raio, variantes, cores), rode e copie o PNG. O nó usa `no_<quadro>.png`. Sem folha, o jogo usa a comum ou o nó 1. Quem desenha é `scripts/desenho_manchas.gd`, que não pode sortear nada.
7. **Prêmio ao estourar** (solvente, anil) fica em `_estourou`, em `scripts/jogo.gd`.
8. **Cartão da primeira vez.** Título e texto em `dados/textos.csv` (`NOVA_<TIPO>` e `NOVA_<TIPO>_TEXTO`, quatro línguas) e uma linha em `scripts/novidades.gd`. Diga o que ela faz e o que o jogador deve fazer, em duas ou três frases de gente. `teste_idiomas.gd` acusa tipo sem cartão.
9. **Confira** com `conferir-jogo`. Se a mancha só está em telas novas, as partidas das telas antigas devem continuar iguais até chegar nelas.
