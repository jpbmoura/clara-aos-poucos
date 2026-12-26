# Localização

O português é o original e só muda com Jota. As outras línguas contam a mesma coisa como alguém dali contaria; tradução ao pé da letra só quando soa natural.

## Onde fica cada texto
- Interface: colunas `en`, `es` e `zh` de `dados/textos.csv`.
- Cartas, nomes, pistas, regras, final, licenças e árvore: `dados/idiomas/<língua>.json`. As telas são guardadas pelo `id`, os potes também.
- O que faltar no arquivo da língua aparece em português. `testes/teste_idiomas.gd` acusa texto faltando, letra que a fonte não tem e texto que não cabe.
- Texto de pote (regra de Jota): diz exatamente o que o pote aumenta ou faz, e mais nada. Sem imagem, sem história e sem falar de outro pote à toa. Potes com o mesmo efeito têm o mesmo texto.
- Unidade de pote, em todas as línguas: diz quanto. `{}` é o lugar do número; `singular|plural` quando muda. No chinês, um espaço separa o número do resto, porque a ficha escreve "力道 +20% > +44%".
- Ver numa língua: `<godot> --path . -- --idioma=en`. A escolha do jogador fica nas opções.

## Regras de tom
- Helena tem 73 anos, é simpática, seca e um pouco teimosa. Trata quem restaura com cerimônia: "usted" e "您".
- Frases de gente. Nada de frase de efeito, de poesia acrescentada nem de explicação que o português não dá.
- Antes do final, nenhuma palavra pode sugerir que Clara morreu: evitar eufemismos ("what became of her", 走了, 离开了) e, no chinês, 多摆一副碗筷, costume ligado a parente falecido. Por isso é "um prato" (盘子).
- O quadro 2 não diz se o bebê é menino ou menina.
- O nome do jogo é "Clara, Little by Little" em todas as línguas, menos em português (decisão de Jota). Não traduzir. A carta final diz "aos poucos" na língua de cada um.
- Espanhol: um só, neutro. Evitar palavra que muda de país para país.
- Chinês: simplificado. O português não diz qual irmã é a mais velha; o chinês obriga, e Clara é 姐姐. Na carta do quadro 4 o nome sai como 克拉拉（Clara）, para a letra C do berço fazer sentido.

## Números
De 10 mil em diante, abreviados com ponto: 12.3K, 1.2B, 3.9T (formato pedido por Jota). Em chinês, 万, 亿 e 万亿, como se lê lá: 1.23万, 12亿. Quem faz é `Idioma.curto`.

## Glossário
Nomes decididos por Jota em 23/12/2026. Entre parênteses, como o código e os dados chamam a mesma coisa: lá o nome antigo fica. Para quem joga, só o novo.

| Português | Inglês | Espanhol | Chinês |
|---|---|---|---|
| rodada (código: run) | run | partida | 局 |
| mancha | stain | mancha | 污渍 |
| mancha escura (mestra) | dark stain | mancha oscura | 深色污渍 |
| crosta (nó) | crust | costra | 硬壳 |
| pincel (cursor, quadrado) | brush | pincel | 画笔 |
| onda (de manchas) | wave | oleada | 波 |
| onda (do mar) | swell | ola | 浪 |
| pincelada (golpe) | stroke | pincelada | 一笔, 笔触 |
| batida | beat | pulso | 拍 |
| compasso | bar | compás | 小节 |
| pigmento (pixels) | pigment | pigmento | 色粉 |
| solvente | solvent | disolvente | 溶剂 |
| anil | indigo | añil | 靛蓝 |
| tinta | paint, color | pintura, color ("tinta" é de caneta) | 颜料 |
| pote (upgrade) | jar | tarro | 颜料罐 |
| bancada | bench | mesa de trabajo | 工作台 |
| parte do quadro (tela) | part | parte | 部分 |
| pista | clue | pista | 线索 |
| ateliê do jogador | workshop | taller | 工作室 |
| O Ateliê (quadro 10) | The Studio | El estudio | 画室 |
| O Colo (quadro 9) | In Her Arms | En brazos | 怀抱 |

## Fontes
Jersey 15 não tem chinês: o que falta sai de Fusion Pixel 12. A assinatura chinesa de Helena vem de Long Cang, recortada só com 海伦娜. As duas são OFL e entram em `scripts/idioma.gd`. Caractere chinês é mais alto que letra latina; confira a tela.
