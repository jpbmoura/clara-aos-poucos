---
name: novo-quadro
description: Acrescenta um quadro ou uma tela ao jogo Clara, aos Poucos - arte, textos, pistas, nó, manchas e dureza. Use ao implementar os quadros 4 a 10 ou ao mudar a ordem das telas.
---

# Novo quadro

Cada tela é uma entrada em `dados/quadros.json`; um quadro com três telas são três entradas com o mesmo `quadro`. A ordem da lista é a ordem do jogo.

1. **Arte.** Dois PNG em `arte/`, `<id>_verdadeira.png` e `<id>_falsa.png`, de 288x162 (3x3 pixels por bloco). Fora do nó, as duas só diferem nas pistas. Na falsa, alfa 0 quer dizer "sem camada azul aqui". Os `.aseprite` e geradores ficam em `arte-fonte/`.
2. **Entrada nos dados.** Copie a tela mais parecida e troque:

   | Campo | O que é |
   |---|---|
   | `id` | minúsculo, sem acento, único. O save usa o id: **nunca renomeie nem reaproveite um id publicado** |
   | `temas` | músicas que se alternam, uma por rodada: entradas de `dados/musica.json`; hoje `pulso`, `passos` e `fundo` em todos os quadros |
   | `quadro`, `tela` | número do quadro e `[esta, total]` |
   | `carta`, `carta_metade`, `regra` | textos aprovados do GDD, sem reescrever |
   | `pistas` | três, com `nome` e `area` em blocos `[x, y, largura, altura]` numa parede de 96x54 |
   | `no`, `vida_no` | área do nó em blocos e vida. Tela sem nó não tem `no` |
   | `demaos` | camadas de azul por bloco: 1 nos quadros 1 a 3, 2 em 4 e 5, 3 em 6 e 7, 4 no 8, 5 em 9 e 10 |
   | `chefe` | arquivo do nó em `scripts/manchas/`; sem ele, `no` |
   | `manchas` | tipos sorteados além da comum; veja `nova-mancha` |
   | `esponja` | parte da força da Esponja nesta tela (1 se faltar). Ela limpa por batida sem passar por `adere`: em tela com `adere` acima de 150, é quase ela sozinha que decide a duração |
   | `dureza`, `adere`, `valor`, `alcance` | vida das manchas, resistência da sujeira, preço do pixel, alcance do respingo |
   | `ritmo_ref` | andamento em que os números foram ajustados: 80 para tela nova |
   | `mare` | só se houver maré |
   | `pano` | `true` nas telas com o pano que esconde manchas |

3. **Inserir no meio é seguro.** O save guarda cada tela pelo id. `scripts/progresso.gd` só precisa mudar se um campo salvo mudar; nesse caso suba `VERSAO`, escreva a conversão e um caso em `testes/teste_save.gd`.
4. **Ritmo.** Ajuste com a skill `balancear-arvore`. Do quadro 4 em diante a sujeira precisa resistir muito mais, senão a tela acaba em uma ou duas runs.
5. **Árvore.** Terminar um quadro dá a tinta dele, que abre uma ferramenta nova e os potes ligados a ela. Eles já têm código, mas a força foi escolhida sem o quadro existir: jogue a tela com eles (`--tem=vela:1,pavio:2`) e ajuste se um deles dominar ou não fizer diferença.
6. **Confira** com `conferir-jogo` (completo) e olhe a tela com `--quadro=<posição na lista, de 0> --foto=<pasta>`: pistas e nó devem cair sobre o desenho certo.

7. **Outras línguas.** `regra`, `carta`, `carta_metade` e nomes das pistas também em `dados/idiomas/{en,es,zh}.json`, na mesma ordem, seguindo `ferramentas/localizacao.md`. `teste_idiomas.gd` acusa o que faltar.

Antes do fim do jogo, nenhum texto pode revelar a morte de Clara nem explicar a fita, a cadeira vazia ou a frase do pai.
