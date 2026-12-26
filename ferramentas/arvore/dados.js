// Árvore de upgrades: tudo que o jogo e a página precisam saber de cada pote.
// Preço "rel" está em runs: 1 = o que uma run típica rende no começo do quadro "faixa".
// economia.js transforma isso em pixels e guarda o resultado em PRECOS (no fim deste arquivo).
var QUADROS = [
  { nome: 'O Casamento', ano: 1916, telas: 1, tinta: 'Ouro da aliança', cor: '#e3ad3c' },
  { nome: 'O Berço', ano: 1918, telas: 1, tinta: 'Branco do enxoval', cor: '#e6dcc4' },
  { nome: 'A Praia', ano: 1921, telas: 2, tinta: 'Turquesa do mar', cor: '#3aa99f' },
  { nome: 'O Batizado', ano: 1922, telas: 2, tinta: 'Rosa da manta', cor: '#d68a86' },
  { nome: 'O Quintal', ano: 1926, telas: 3, tinta: 'Verde da mangueira', cor: '#6d9a4e' },
  { nome: 'A Escola', ano: 1929, telas: 3, tinta: 'Ocre do portão', cor: '#b9803a' },
  { nome: 'O Baile', ano: 1936, telas: 3, tinta: 'Vinho do salão', cor: '#94365a' },
  { nome: 'A Estação', ano: 1941, telas: 4, tinta: 'Cinza da fumaça', cor: '#8791a8' },
  { nome: 'O Colo', ano: 1945, telas: 3, tinta: 'Âmbar da janela', cor: '#e58f3f' },
  { nome: 'O Ateliê', ano: 1945, telas: 3, tinta: 'Vermelho da fita', cor: '#e0322f' }
];

// Os tipos de pote, na ordem da legenda. Cada um segue pelo seu ramo e tem a sua cor na bancada.
// O verde fica livre: é a cor do que dá para comprar.
var RAMOS = {
  forca: { nome: 'Força', cor: '#c9643a' }, limpeza: { nome: 'Limpeza', cor: '#4877d8' }, solvente: { nome: 'Solvente', cor: '#2b9c95' },
  pigmento: { nome: 'Pigmento', cor: '#d59a26' }, ferramentas: { nome: 'Ferramentas', cor: '#bf5590' }
};

// v: ['x', base, passo, unidade] = base * passo^nível   ['+', base, passo, unidade] = base + passo * nível
// s: efeito na simulação: d dano, t segundos, g ganho, n manchas, l limpeza, a anil
// trava: só abre com o pote anterior cheio. Tinta: abre quando o quadro "faixa" chega.
var ARVORE = [];
(function () {
  function no(ramo, id, nome, x, y, pai, moeda, rel, cresce, max, faixa, s, v, icone, texto, trava) {
    ARVORE.push({ ramo: ramo, id: id, nome: nome, x: x, y: y, pai: pai, moeda: moeda, rel: rel, cresce: cresce, max: max,
      faixa: faixa, s: s, v: v, icone: icone, texto: texto, trava: !!trava });
  }
  var P = 'pixels', A = 'anil', T = 'tinta';
  // ---- Pincelada
  no('forca', 'forca', 'Força', 0, 0, '', P, 0.2, 1.69, 10, 1, ['d', 1.2], ['x', 100, 1.2, '%'], '1818FFFF18181818', 'Cada pincelada tira mais vida das manchas.');
  no('forca', 'pulso', 'Pulso firme', 1, -1, 'forca', P, 0.5, 1.99, 8, 4, ['d', 1.22], ['x', 100, 1.22, '%'], '1818FF18FF181818', 'A Força continua daqui, com passos maiores.', 1);
  no('forca', 'mestre', 'Mão de mestre', 2, -1, 'pulso', P, 0.6, 2.22, 12, 7, ['d', 1.3], ['x', 100, 1.3, '%'], '1054FE54FE381010', 'A pincelada de quem passou a vida nisso.', 1);
  no('forca', 'largura', 'Largura', 0, -1, 'forca', P, 0.8, 2.22, 8, 1, ['d', 1.12], ['x', 100, 1.09, '%'], 'E7818100008181E7', 'O pincel alcança mais longe.');
  no('forca', 'trincha', 'Trincha', -1, -1, 'largura', A, 11, 1, 1, 3, ['d', 1.3], ['+', 0, 40, '% de alcance'], '1818187E7E007E5A', 'Troca o pincel fino por um largo, que alcança muito mais.', 1);
  no('forca', 'forte', 'Batida forte', -1, -2, 'largura', P, 1, 1.99, 6, 1, ['d', 1.07], ['+', 100, 35, '%'], '185A3CFFFF3C5A18', 'A primeira pincelada de cada compasso bate mais.');
  no('forca', 'acorde', 'Acorde', -1, -3, 'forte', A, 14, 1, 1, 3, ['d', 1.25], ['+', 0, 3, 'x na quinta pincelada'], '3E22222266EE4400', 'Acerte quatro batidas seguidas e a quinta sai tripla, com um acorde.');
  no('forca', 'certeiro', 'Pincelada de sorte', -2, -2, 'forte', P, 1, 1.99, 8, 2, ['d', 1.09], ['+', 0, 5, '% de chance'], '181800DBDB001818', 'Algumas pinceladas saem douradas e valem o triplo.');
  no('forca', 'dourado', 'Pincelada dourada', -2, -3, 'certeiro', P, 0.9, 2.22, 6, 5, ['d', 1.12], ['+', 300, 50, '%'], '101038FE38101000', 'A pincelada dourada bate ainda mais.');
  no('forca', 'demao1', 'Primeira demão', -3, -2, 'certeiro', P, 0.8, 2.11, 6, 4, ['d', 1.09], ['+', 0, 25, '% em mancha inteira'], 'FFFF5A5210000000', 'A primeira pincelada em cada mancha pega em cheio.');
  no('forca', 'demao2', 'Última demão', -3, -3, 'demao1', P, 0.8, 2.11, 6, 6, ['d', 1.12], ['+', 0, 25, '% abaixo da metade'], '00000010525AFFFF', 'Mancha pela metade se solta mais fácil.');
  no('forca', 'braco', 'Braço solto', -4, -2, 'demao1', P, 2.5, 3.2, 4, 5, ['d', 1.45], ['^', 100, 1.3, '%', 0.1], '060F1E3C78F0E040', 'A pincelada vem do ombro. Cada nível soma mais força que o anterior.');
  no('forca', 'corpo', 'Corpo todo', -4, -3, 'braco', P, 2.5, 2.5, 6, 8, ['d', 1.65], ['^', 100, 1.4, '%', 0.1], '1818FF7E3C3C66C3', 'O corpo inteiro vai na pincelada. Cada nível pesa mais que o último.', 1);
  no('forca', 'bisturi', 'Bisturi', 0, -3, 'contratempo', P, 1, 2.22, 8, 2, ['b', 1.18], ['+', 100, 25, '% contra a crosta'], '03070E1C38304080', 'Mais dano na crosta, a última luta de cada quadro.');
  no('forca', 'contratempo', 'Contratempo', 0, -2, 'largura', A, 1, 1.8, 3, 1, ['d', 1.17], ['+', 0, 20, '% de força'], '10387C11133E1210', 'Uma pincelada a mais entre as batidas.');
  // ---- Solvente
  no('solvente', 'frasco', 'Frasco', -1, 0, 'forca', P, 0.7, 1.82, 10, 1, ['t', 2], ['+', 20, 2, ' s'], '3C181824427E7E3C', 'Mais solvente no início da rodada.');
  no('solvente', 'garrafao', 'Garrafão', -2, -1, 'frasco', P, 0.8, 2.22, 6, 5, ['t', 2.5], ['+', 0, 2.5, ' s a mais'], '183C187EFFFFFF7E', 'Um frasco maior ao lado do primeiro.', 1);
  no('solvente', 'luva', 'Luva', -2, 0, 'frasco', P, 1.1, 2.22, 5, 1, ['t', 0.8], ['x', 3, .8, ' s'], 'FF81BDBDBD5A2418', 'Encostar numa mancha custa menos solvente.');
  no('solvente', 'reflexo', 'Reflexo', -3, -1, 'luva', A, 11, 1, 1, 3, ['d', 1.06], ['+', 0, 100, '% de dano em volta'], '91523C3FFC3C4A89', 'Se uma mancha encosta, o pincel revida e empurra todas em volta.');
  no('solvente', 'folego', 'Último fôlego', -3, 0, 'luva', A, 2, 2, 2, 1, ['t', 4], ['+', 0, 5, ' s'], '66FFFFFF7E3C1800', 'Uma vez por rodada, o solvente que acabou volta.');
  no('forca', 'embalo', 'Embalo', 3, -2, 'elo', A, 20, 1.7, 3, 4, ['d', 1.15], ['+', 0, 1, '% por segundo'], '0101050515155555', 'Quanto mais a rodada dura, mais forte é a pincelada. O pincel vai acendendo.');
  no('solvente', 'gotas', 'Gotas', -3, 1, 'luva', P, 1, 2.11, 6, 1, ['t', 0.8], ['+', 3, .8, ' s'], '1038387C7C7C3800', 'As gotas de solvente devolvem mais tempo.');
  no('solvente', 'contagotas', 'Conta-gotas', -4, 1, 'gotas', P, 0.8, 2.22, 5, 3, ['t', 0.8], ['+', 0, 1, '% por estouro'], '060F3E1C2C400080', 'Qualquer mancha pode soltar uma gota ao estourar.');
  no('solvente', 'tampa', 'Tampa', -4, 0, 'folego', P, 0.8, 2.22, 6, 5, ['t', 1], ['x', 100, .96, '% da velocidade'], '7E7E3C3C3C3C1800', 'O solvente escorre mais devagar.');
  no('solvente', 'reaproveitar', 'Coador', -4, 2, 'contagotas', A, 48, 1.7, 3, 5, ['t', 1.5], ['+', 0, 2, ' s por mancha escura'], '3C428101F1C1A21C', 'Cada mancha escura que estoura devolve solvente coado.');
  // ---- Colheita
  no('pigmento', 'peneira', 'Peneira', 1, 0, 'forca', P, 0.8, 1.88, 10, 1, ['g', 1.13], ['x', 100, 1.13, '%'], 'FFABD57E18002410', 'Tudo rende mais pigmento.');
  no('pigmento', 'fina', 'Peneira fina', 1, 1, 'peneira', P, 0.8, 2.22, 12, 6, ['g', 1.17], ['x', 100, 1.17, '%'], 'FFDBFF5A3C005A24', 'Pega o que a primeira deixava passar.', 1);
  no('pigmento', 'premio', 'Onda limpa', 2, 0, 'peneira', P, 1.2, 2.11, 6, 1, ['g', 1.05], ['+', 0, 15, '% de bônus'], '3C4299BDBD99423C', 'Acabar com a onda antes da próxima rende um bônus.');
  no('pigmento', 'veio', 'Veio de anil', 3, 0, 'premio', P, 4, 7.22, 2, 1, ['a', 1], ['+', 1, 1, ' por mancha escura'], '18245ABDBD5A2418', 'As manchas escuras soltam mais anil.');
  no('pigmento', 'chamariz', 'Chamariz', 4, 0, 'veio', A, 16, 2.2, 1, 3, ['m', 1], ['+', 0, 1, ' mancha escura a mais'], '183C7EFFFF7E3C18', 'Mais uma mancha escura a cada três ondas.');
  no('pigmento', 'enxame', 'Enxame', 2, 1, 'premio', P, 1.5, 2.46, 4, 1, ['n', 1.12], ['+', 100, 15, '% de manchas'], 'C6C600181800C6C6', 'Vêm mais manchas por onda: mais perigo e mais pigmento.');
  no('pigmento', 'nuvem', 'Nuvem', 3, 1, 'enxame', P, 0.9, 2.46, 5, 7, ['n', 1.14], ['+', 100, 20, '% de manchas'], 'DBDB00DBDB00DBDB', 'O Enxame continua daqui. O quadro enche.', 1);
  no('pigmento', 'pepita', 'Pepita', 3, 2, 'enxame', P, 1, 2.11, 5, 2, ['g', 1.07], ['+', 0, 1, '% de chance'], '003C7EDFBFFF7E3C', 'De vez em quando aparece uma mancha dourada. Vale vinte.');
  no('pigmento', 'dobra', 'Dobra', 2, 2, 'enxame', P, 0.9, 2.22, 5, 5, ['g', 1.08], ['+', 0, 8, '% de chance'], '00A7A147A4A70000', 'Um estouro pode render em dobro.');
  no('pigmento', 'lupa', 'Lupa', 4, 2, 'pepita', A, 3, 1, 1, 2, ['g', 1.03], ['+', 0, 1, ' pista por perto'], '38448282443C0603', 'As pistas escondidas brilham quando o pincel passa perto.');
  // ---- Respingo e estouro
  no('limpeza', 'respingo', 'Respingo', -1, 1, 'forca', P, 0.7, 1.88, 10, 1, ['l', 7], ['+', 30, 7, ' blocos'], '104418BC3D184210', 'Cada mancha que estoura limpa mais do quadro.');
  no('limpeza', 'poca', 'Poça', -1, 2, 'respingo', P, 0.8, 2.22, 10, 5, ['l', 10], ['+', 0, 10, ' blocos a mais'], '914A3CFE7F3C5289', 'O respingo se espalha antes de secar.', 1);
  no('limpeza', 'esponja', 'Esponja', -2, 1, 'respingo', P, 1.2, 2.22, 5, 2, ['l', 4], ['+', 0, 3, ' blocos por batida'], '7EFFDBFFB7FF7E00', 'Só de passar, o pincel já vai limpando a sujeira.');
  no('limpeza', 'enxague', 'Enxágue', -2, 2, 'respingo', P, 1, 2.5, 4, 7, ['l', 18], ['^', 100, 1.2, '% de limpeza', 0.1], '183C7EFFFF7E0055', 'Respingo, Poça e Esponja limpam mais. Cada nível rende mais que o anterior.');
  no('limpeza', 'enxurrada', 'Enxurrada', -3, 2, 'enxague', P, 2, 2.2, 5, 9, ['l', 26], ['^', 100, 1.2, '% de limpeza', 0.1], 'C6EF39C6EF39C6EF', 'A água leva tudo de uma vez. Cada nível arrasta mais sujeira que o último.', 1);
  no('forca', 'corrente', 'Corrente', 1, -2, 'largura', P, 2.4, 2.72, 4, 1, ['d', 1.12], ['+', 0, 1, ' saltos'], 'C0C0201818040303', 'O estouro salta para as manchas vizinhas.');
  no('forca', 'elo', 'Elo', 2, -2, 'corrente', P, 0.8, 2.22, 4, 4, ['d', 1.08], ['+', 60, 10, '% da força'], 'C0C32B1818D4C303', 'O salto perde menos força no caminho.');
  no('forca', 'espirro', 'Espirro', 1, -3, 'corrente', A, 5, 1, 1, 2, ['d', 1.25], ['+', 0, 4, ' pingos'], '8142001818004281', 'Cada mancha estourada atira pingos que ferem as outras.');
  no('forca', 'pingos', 'Mais pingos', 2, -3, 'espirro', P, 0.9, 2.22, 4, 4, ['d', 1.08], ['+', 4, 1, ' pingos'], '081C1C48E2E74200', 'Mais pingos por estouro.');
  no('forca', 'pingo2', 'Pingo grosso', 3, -3, 'pingos', P, 0.9, 2.22, 6, 6, ['d', 1.1], ['+', 50, 20, '% da força'], '183C3C7EFFFF7E3C', 'Os pingos atravessam a primeira mancha e batem mais.');
  // ---- Tintas: uma por quadro vencido
  no('ferramentas', 'luz', 'Segunda luz', 0, 3.25, 'forca', T, 1, 1, 1, 2, ['d', 1.4], ['+', 0, 1, ' luz'], 'FC84849FF111111F', 'Um pincel menor sai do seu e caça manchas sozinho.');
  no('ferramentas', 'luzforte', 'Luz forte', 0, 4.25, 'luz', P, 0.9, 1.99, 6, 2, ['d', 1.07], ['+', 30, 12, '% da força'], 'FFFFC3C3C3C3FFFF', 'As luzes que caçam sozinhas batem mais.');
  no('ferramentas', 'luzligeira', 'Luz ligeira', 0, 5.25, 'luzforte', P, 0.9, 1.99, 5, 3, ['d', 1.06], ['x', 100, 1.2, '%'], '88CC66333366CC88', 'As luzes correm mais depressa.');
  no('ferramentas', 'luz3', 'Outras luzes', 0, 6.25, 'luzligeira', A, 27, 2, 2, 4, ['d', 1.2], ['+', 1, 1, ' luzes'], 'E0A0E70577507000', 'Mais uma luz sai para ajudar.');

  no('ferramentas', 'mare', 'Maré', -1.5, 3.25, 'luz', T, 1, 1, 1, 3, ['d', 1.45], ['+', 0, 1, ' onda a cada 8 batidas'], '0030488502609609', 'De tempos em tempos, uma onda parte do pincel. Alcança até debaixo da água.');
  no('ferramentas', 'cheia', 'Maré cheia', -1.5, 4.25, 'mare', P, 0.8, 1.99, 6, 3, ['d', 1.08], ['+', 100, 40, '% da força'], '3048840330488403', 'A onda bate mais e vai mais longe.');
  no('ferramentas', 'ressaca', 'Ressaca', -1.5, 5.25, 'cheia', A, 16, 1.8, 2, 3, ['d', 1.14], ['+', 8, -2, ' batidas'], '3C4281808F834538', 'A onda volta mais cedo.');
  no('ferramentas', 'sal', 'Sal', -1.5, 6.25, 'ressaca', P, 1, 2.11, 5, 3, ['d', 1.09], ['+', 0, 20, '% de dano'], '24004900183C7EFF', 'Mancha sobre a pintura já limpa resseca e sofre mais.');
  no('pigmento', 'rede', 'Rede', 4, -1, 'veio', P, 1, 2.11, 5, 3, ['g', 1.07], ['+', 100, 25, '%'], '925A245A925A2418', 'Três estouros na mesma pincelada rendem mais pigmento.');

  no('ferramentas', 'vela', 'Vela', 1.5, 3.25, 'luz', T, 1, 1, 1, 4, ['d', 1.45], ['+', 0, 1, ' vela'], '101818003C3C3C7E', 'Onde o pincel para, fica uma vela acesa, batendo sozinha.');
  no('ferramentas', 'pavio', 'Pavio', 1.5, 4.25, 'vela', P, 0.8, 1.99, 5, 4, ['d', 1.07], ['+', 4, 1, ' s'], '7E4224181824427E', 'A vela dura mais.');
  no('ferramentas', 'chama', 'Chama', 1.5, 5.25, 'pavio', P, 0.8, 1.99, 6, 4, ['d', 1.09], ['+', 50, 15, '% da força'], '1018383C7E6E663C', 'A vela queima mais forte e mais longe.');
  no('ferramentas', 'procissao', 'Procissão', 1.5, 6.25, 'chama', A, 27, 1.7, 3, 4, ['d', 1.15], ['+', 1, 1, ' velas'], '44440066666666FF', 'Mais velas acesas ao mesmo tempo.');
  no('pigmento', 'benta', 'Água benta', 5, -1, 'rede', P, 1, 2.11, 5, 4, ['g', 1.07], ['+', 0, 10, ' por gota'], '10386CC66C6C7C38', 'As gotas de solvente também rendem pigmento.');

  no('ferramentas', 'pendulo', 'Pêndulo', -3, 3.25, 'mare', T, 1, 1, 1, 5, ['d', 1.45], ['+', 0, 1, ' balanço'], 'FF10100808040E0E', 'Um peso balança em volta do pincel e bate em tudo por onde passa.');
  no('ferramentas', 'peso', 'Peso', -3, 4.25, 'pendulo', P, 0.8, 1.99, 8, 5, ['d', 1.1], ['+', 60, 15, '% da força'], '1824187EFFFFFF7E', 'O pêndulo bate mais.');
  no('ferramentas', 'corda', 'Corda longa', -3, 5.25, 'peso', P, 0.8, 1.99, 5, 5, ['d', 1.08], ['x', 100, 1.12, '%'], '1008100810081C1C', 'O balanço vai mais longe.');
  no('ferramentas', 'dois', 'Dois balanços', -3, 6.25, 'corda', A, 114, 1, 1, 5, ['d', 1.25], ['+', 1, 1, ' pesos'], 'FF2424424281C3C3', 'Um segundo peso, do outro lado.');
  no('pigmento', 'impulso', 'Impulso', 6, -1, 'benta', P, 1, 2.11, 5, 5, ['g', 1.08], ['+', 0, 12, '% em movimento'], '080C0EFFFF0E0C08', 'Estourar em movimento rende mais.');

  no('ferramentas', 'giz', 'Giz', 3, 3.25, 'vela', T, 1, 1, 1, 6, ['d', 1.45], ['+', 0, 1, ' traço'], '060F1E3C78F06000', 'O pincel deixa um risco de giz que fere quem encosta.');
  no('ferramentas', 'gizgrosso', 'Giz grosso', 3, 4.25, 'giz', P, 0.8, 1.99, 8, 6, ['d', 1.1], ['+', 25, 8, '% da força'], 'FF00FFFF00FFFFFF', 'O risco fica mais largo e fere mais.');
  no('ferramentas', 'traco', 'Traço longo', 3, 5.25, 'gizgrosso', P, 0.8, 1.99, 5, 6, ['d', 1.08], ['+', 1.5, .5, ' s'], '609091090A040000', 'O risco demora mais a sumir.');
  no('ferramentas', 'fila', 'Fila', 3, 6.25, 'traco', A, 171, 1, 1, 6, ['d', 1.25], ['+', 0, 25, '% do dano repassado'], '0000DBFFDB000000', 'Ferir uma mancha fere também as outras do mesmo tipo.');
  no('pigmento', 'recreio', 'Recreio', 5, 0, 'chamariz', P, 1.2, 2.72, 3, 6, ['g', 1.1], ['+', 0, 1, ' onda boa a cada 5'], '183C3C3C7EFF0018', 'Toca o sinal: uma onda fácil e cheia de pigmento.');

  no('ferramentas', 'par', 'Par', -4.5, 3.25, 'pendulo', T, 1, 1, 1, 7, ['d', 1.5], ['+', 0, 50, '% da força'], 'F09090F00F09090F', 'Um segundo pincel dança do outro lado, espelhando o seu gesto.');
  no('ferramentas', 'passo', 'Passo junto', -4.5, 4.25, 'par', P, 0.8, 1.99, 8, 7, ['d', 1.1], ['+', 50, 10, '% da força'], '60F0F0660F0F0600', 'O par bate quase tão forte quanto você.');
  no('ferramentas', 'giro', 'Giro', -4.5, 5.25, 'passo', A, 247, 1, 1, 7, ['d', 1.25], ['+', 0, 1, ' giro por encontro'], '3C4299A5A19E403E', 'Quando os dois se encontram, a pincelada varre um círculo.');
  no('pigmento', 'salao', 'Salão cheio', 4, 1, 'nuvem', P, 1, 2.22, 5, 7, ['n', 1.12], ['+', 100, 15, '% de manchas'], '6C6C00DBDB006C6C', 'Mais manchas entram na pista.');

  no('ferramentas', 'trilho', 'Trilho', 4.5, 3.25, 'giz', T, 1, 1, 1, 8, ['d', 1.5], ['+', 0, 1, ' trem por compasso'], '24FF2424FF2424FF', 'A cada compasso, um trem de luz cruza o quadro na altura do pincel.');
  no('ferramentas', 'locomotiva', 'Locomotiva', 4.5, 4.25, 'trilho', P, 0.8, 1.99, 10, 8, ['d', 1.1], ['+', 80, 20, '% da força'], '07E547FFFFFF6666', 'O trem bate mais.');
  no('ferramentas', 'dupla', 'Via dupla', 4.5, 6.25, 'apito', A, 323, 1, 1, 8, ['d', 1.25], ['+', 1, 1, ' trilhos'], 'E7A5E7A5E7A5E7A5', 'Outro trem cruza o quadro de cima a baixo.');
  no('ferramentas', 'apito', 'Apito', 4.5, 5.25, 'locomotiva', A, 114, 1.5, 3, 8, ['d', 1.08], ['+', 0, 1, ' s a cada 16 batidas'], '003FFFDCDC780000', 'O trem apita e todas as manchas param para ouvir.');
  no('ferramentas', 'bagagem', 'Bagagem', 6, 6.25, 'dupla', P, 1, 1.77, 8, 8, ['g', 1.09], ['+', 0, 2, '% por onda'], '3C24FFDBDBDBFF00', 'Quanto mais ondas você aguenta, mais a rodada rende no fim.');

  no('ferramentas', 'cantiga', 'Cantiga', -6, 3.25, 'par', T, 1, 1, 1, 9, ['d', 1.5], ['+', 0, 1, ' nota por batida'], '0F0909093B7B3200', 'Sobre a pintura limpa, cada batida solta uma nota que procura uma mancha.');
  no('ferramentas', 'voz', 'Voz', -6, 4.25, 'cantiga', P, 0.5, 1.67, 10, 9, ['d', 1.1], ['+', 60, 15, '% da força'], '1132F4F4F4F43211', 'As notas batem mais.');
  no('ferramentas', 'colo', 'Colo', -6, 5.25, 'voz', P, 0.5, 1.67, 6, 9, ['t', 1], ['+', 0, 10, '% mais lentas'], '00181881C37E3C00', 'As manchas ficam mansas perto do pincel.');
  no('ferramentas', 'refrao', 'Refrão', -6, 6.25, 'colo', A, 418, 1, 1, 9, ['d', 1.25], ['+', 1, 1, ' notas'], '0B0B2B0B2B0B0B0B', 'Cada nota volta e bate outra vez.');
  no('pigmento', 'manta', 'Manta', 6, 0, 'recreio', P, 0.6, 1.67, 8, 9, ['g', 1.09], ['+', 0, 20, '% no limpo'], 'FFAAD5AAD5AAFFAA', 'Estourar sobre a pintura limpa rende mais.');

  no('ferramentas', 'obra', 'Obra inteira', 6, 3.25, 'trilho', T, 1, 1, 1, 10, ['d', 1.6], ['+', 0, 1, ' vez a cada 4 compassos'], 'FF81BDA5A5BD81FF', 'Luz, onda, vela, pêndulo, giz, par, trem e canto batem todos juntos.');
  no('ferramentas', 'poucos', 'Aos poucos', 6, 4.25, 'obra', P, 0.35, 1.21, 20, 10, ['d', 1.1], ['x', 100, 1.1, '% em tudo'], '03030F0F3F3FFFFF', 'Tudo melhora mais um pouco, até o último quadro.');
})();
var POR_ID = {};
ARVORE.forEach(function (u) { POR_ID[u.id] = u; });
