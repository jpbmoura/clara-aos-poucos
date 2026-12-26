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
// Sexto valor de v: quanto do número cru vale 100% na ficha, para o que o jogo conta em blocos.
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
  no('forca', 'forca', 'Força', 0, 0, '', P, 0.2, 1.69, 10, 1, ['d', 1.2], ['x', 100, 1.2, '+{}% de força'], '1818FFFF18181818', 'Aumenta a força da pincelada.');
  no('forca', 'pulso', 'Pulso firme', 1, -1, 'forca', P, 0.5, 1.99, 8, 4, ['d', 1.22], ['x', 100, 1.22, '+{}% de força'], '1818FF18FF181818', 'Aumenta a força da pincelada.', 1);
  no('forca', 'mestre', 'Mão de mestre', 2, -1, 'pulso', P, 0.6, 2.22, 12, 7, ['d', 1.3], ['x', 100, 1.3, '+{}% de força'], '1054FE54FE381010', 'Aumenta a força da pincelada.', 1);
  no('forca', 'largura', 'Largura', 0, -1, 'forca', P, 0.8, 2.22, 8, 1, ['d', 1.12], ['x', 100, 1.09, '+{}% de tamanho'], 'E7818100008181E7', 'Aumenta o tamanho do pincel.');
  no('forca', 'trincha', 'Trincha', -1, -1, 'largura', A, 11, 1, 1, 3, ['d', 1.3], ['+', 0, 40, '+{}% de tamanho'], '1818187E7E007E5A', 'Aumenta o tamanho do pincel.', 1);
  no('forca', 'forte', 'Batida forte', -1, -2, 'largura', P, 1, 1.99, 6, 1, ['d', 1.07], ['+', 100, 35, '+{}% de força'], '185A3CFFFF3C5A18', 'Aumenta a força da primeira pincelada de cada compasso.');
  no('forca', 'acorde', 'Acorde', -1, -3, 'forte', A, 14, 1, 1, 3, ['d', 1.25], ['+', 0, 3, '{}x a força'], '3E22222266EE4400', 'Depois de quatro pinceladas certeiras seguidas, a próxima sai mais forte.');
  no('forca', 'certeiro', 'Pincelada de sorte', -2, -2, 'forte', P, 1, 1.99, 8, 2, ['d', 1.09], ['+', 0, 5, '{}% de chance'], '181800DBDB001818', 'Dá chance de a pincelada sair dourada, que é mais forte.');
  no('forca', 'dourado', 'Pincelada dourada', -2, -3, 'certeiro', P, 0.9, 2.22, 6, 5, ['d', 1.12], ['+', 300, 50, '{}% da força normal'], '101038FE38101000', 'Aumenta a força da pincelada dourada.');
  no('forca', 'demao1', 'Primeira demão', -3, -2, 'certeiro', P, 0.8, 2.11, 6, 4, ['d', 1.09], ['+', 0, 25, '+{}% de dano'], 'FFFF5A5210000000', 'Aumenta o dano em manchas com a vida cheia.');
  no('forca', 'demao2', 'Última demão', -3, -3, 'demao1', P, 0.8, 2.11, 6, 6, ['d', 1.12], ['+', 0, 25, '+{}% de dano'], '00000010525AFFFF', 'Aumenta o dano em manchas com menos da metade da vida.');
  no('forca', 'braco', 'Braço solto', -4, -2, 'demao1', P, 2.5, 3.2, 4, 5, ['d', 1.45], ['^', 100, 1.3, '+{}% de força', 0.1], '060F1E3C78F0E040', 'Aumenta a força da pincelada.');
  no('forca', 'corpo', 'Corpo todo', -4, -3, 'braco', P, 2.5, 2.5, 6, 8, ['d', 1.65], ['^', 100, 1.4, '+{}% de força', 0.1], '1818FF7E3C3C66C3', 'Aumenta a força da pincelada.', 1);
  no('forca', 'bisturi', 'Bisturi', 0, -3, 'contratempo', P, 1, 2.22, 8, 2, ['b', 1.18], ['+', 100, 25, '+{}% de dano'], '03070E1C38304080', 'Aumenta o dano na crosta.');
  no('forca', 'contratempo', 'Contratempo', 0, -2, 'largura', A, 1, 1.8, 3, 1, ['d', 1.17], ['+', 0, 20, '{}% da força normal'], '10387C11133E1210', 'Dá uma pincelada extra entre as batidas.');
  // ---- Solvente
  no('solvente', 'frasco', 'Frasco', -1, 0, 'forca', P, 0.7, 1.82, 10, 1, ['t', 2], ['+', 20, 2, '{} s de solvente'], '3C181824427E7E3C', 'Aumenta o solvente do início da rodada.');
  no('solvente', 'garrafao', 'Garrafão', -2, -1, 'frasco', P, 0.8, 2.22, 6, 5, ['t', 2.5], ['+', 0, 2.5, '+{} s de solvente'], '183C187EFFFFFF7E', 'Aumenta o solvente do início da rodada.', 1);
  no('solvente', 'luva', 'Luva', -2, 0, 'frasco', P, 1.1, 2.22, 5, 1, ['t', 0.8], ['x', 3, .8, '{} s por toque'], 'FF81BDBDBD5A2418', 'Diminui o solvente que você perde ao encostar numa mancha.');
  no('solvente', 'reflexo', 'Reflexo', -3, -1, 'luva', A, 11, 1, 1, 3, ['d', 1.06], ['+', 0, 100, '{}% da força da pincelada'], '91523C3FFC3C4A89', 'Quando uma mancha encosta em você, fere e empurra as que estão em volta.');
  no('solvente', 'folego', 'Último fôlego', -3, 0, 'luva', A, 2, 2, 2, 1, ['t', 4], ['+', 0, 5, '+{} s de solvente'], '66FFFFFF7E3C1800', 'Quando o solvente acaba, devolve uma parte. Funciona uma vez por rodada.');
  no('forca', 'embalo', 'Embalo', 3, -2, 'elo', A, 20, 1.7, 3, 4, ['d', 1.15], ['+', 0, 1, '+{}% por segundo'], '0101050515155555', 'Aumenta a força da pincelada a cada segundo da rodada.');
  no('solvente', 'gotas', 'Gotas', -3, 1, 'luva', P, 1, 2.11, 6, 1, ['t', 0.8], ['+', 3, .8, '+{} s por gota'], '1038387C7C7C3800', 'Aumenta o solvente que cada gota devolve.');
  no('solvente', 'contagotas', 'Conta-gotas', -4, 1, 'gotas', P, 0.8, 2.22, 5, 3, ['t', 0.8], ['+', 0, 1, '{}% de chance'], '060F3E1C2C400080', 'Dá chance de a mancha soltar uma gota de solvente ao estourar.');
  no('solvente', 'tampa', 'Tampa', -4, 0, 'folego', P, 0.8, 2.22, 6, 5, ['t', 1], ['x', 100, .96, '{}% mais devagar'], '7E7E3C3C3C3C1800', 'Faz o solvente acabar mais devagar.');
  no('solvente', 'reaproveitar', 'Coador', -4, 2, 'contagotas', A, 48, 1.7, 3, 5, ['t', 1.5], ['+', 0, 2, '+{} s por mancha escura'], '3C428101F1C1A21C', 'Devolve solvente quando você estoura uma mancha escura.');
  // ---- Colheita
  no('pigmento', 'peneira', 'Peneira', 1, 0, 'forca', P, 0.8, 1.88, 10, 1, ['g', 1.13], ['x', 100, 1.13, '+{}% de pigmento'], 'FFABD57E18002410', 'Aumenta o pigmento que você ganha.');
  no('pigmento', 'fina', 'Peneira fina', 1, 1, 'peneira', P, 0.8, 2.22, 12, 6, ['g', 1.17], ['x', 100, 1.17, '+{}% de pigmento'], 'FFDBFF5A3C005A24', 'Aumenta o pigmento que você ganha.', 1);
  no('pigmento', 'premio', 'Onda limpa', 2, 0, 'peneira', P, 1.2, 2.11, 6, 1, ['g', 1.05], ['+', 0, 15, '+{}% do ganho da onda'], '3C4299BDBD99423C', 'Dá um bônus de pigmento quando você limpa a onda antes da próxima.');
  no('pigmento', 'veio', 'Veio de anil', 3, 0, 'premio', P, 4, 7.22, 2, 1, ['a', 1], ['+', 1, 1, '{} de anil por mancha escura'], '18245ABDBD5A2418', 'Aumenta o anil que cada mancha escura solta.');
  no('pigmento', 'chamariz', 'Chamariz', 4, 0, 'veio', A, 16, 2.2, 1, 3, ['m', 1], ['+', 0, 1, '+{} mancha escura'], '183C7EFFFF7E3C18', 'Aumenta as manchas escuras que aparecem de cada vez.');
  no('pigmento', 'enxame', 'Enxame', 2, 1, 'premio', P, 1.5, 2.46, 4, 1, ['n', 1.12], ['+', 100, 15, '+{}% de manchas'], 'C6C600181800C6C6', 'Aumenta a quantidade de manchas por onda.');
  no('pigmento', 'nuvem', 'Nuvem', 3, 1, 'enxame', P, 0.9, 2.46, 5, 7, ['n', 1.14], ['+', 100, 20, '+{}% de manchas'], 'DBDB00DBDB00DBDB', 'Aumenta a quantidade de manchas por onda.', 1);
  no('pigmento', 'pepita', 'Pepita', 3, 2, 'enxame', P, 1.6, 2.3, 5, 2, ['g', 1.12], ['+', 0, 1, '{} mancha dourada por onda|{} manchas douradas por onda'], '003C7EDFBFFF7E3C', 'Toda onda traz manchas douradas, que valem 10 vezes mais.');
  no('pigmento', 'dobra', 'Dobra', 2, 2, 'enxame', P, 0.9, 2.22, 5, 5, ['g', 1.08], ['+', 0, 8, '{}% de chance'], '00A7A147A4A70000', 'Dá chance de a mancha render o dobro de pigmento.');
  no('pigmento', 'lupa', 'Lupa', 4, 2, 'pepita', A, 3, 1, 1, 2, ['g', 1.03], ['+', 0, 1, '{} pista por vez'], '38448282443C0603', 'Faz as pistas escondidas brilharem quando o pincel passa perto.');
  // ---- Respingo e estouro
  no('limpeza', 'respingo', 'Respingo', -1, 1, 'forca', P, 0.7, 1.88, 10, 1, ['l', 7], ['+', 30, 7, '+{}% de área', 0, 30], '104418BC3D184210', 'Aumenta a área que cada mancha limpa ao estourar.');
  no('limpeza', 'poca', 'Poça', -1, 2, 'respingo', P, 0.8, 2.22, 10, 5, ['l', 10], ['+', 0, 10, '+{}% de área', 0, 30], '914A3CFE7F3C5289', 'Aumenta a área que cada mancha limpa ao estourar.', 1);
  no('limpeza', 'esponja', 'Esponja', -2, 1, 'respingo', P, 1.2, 2.22, 5, 2, ['l', 4], ['+', 0, 3, '{} blocos por batida'], '7EFFDBFFB7FF7E00', 'Faz o pincel limpar o quadro por onde passa.');
  no('limpeza', 'enxague', 'Enxágue', -2, 2, 'respingo', P, 1, 2.5, 4, 7, ['l', 18], ['^', 100, 1.2, '+{}% de área', 0.1], '183C7EFFFF7E0055', 'Aumenta toda a área que você limpa.');
  no('limpeza', 'enxurrada', 'Enxurrada', -3, 2, 'enxague', P, 2, 2.2, 5, 9, ['l', 26], ['^', 100, 1.2, '+{}% de área', 0.1], 'C6EF39C6EF39C6EF', 'Aumenta toda a área que você limpa.', 1);
  no('forca', 'corrente', 'Corrente', 1, -2, 'largura', P, 2.4, 2.72, 4, 1, ['d', 1.12], ['+', 0, 1, '{} mancha atingida|{} manchas atingidas'], 'C0C0201818040303', 'Faz o dano do estouro saltar para manchas vizinhas.');
  no('forca', 'elo', 'Elo', 2, -2, 'corrente', P, 0.8, 2.22, 4, 4, ['d', 1.08], ['+', 60, 10, '{}% da força por salto'], 'C0C32B1818D4C303', 'Aumenta a força que o salto da Corrente mantém.');
  no('forca', 'espirro', 'Espirro', 1, -3, 'corrente', A, 5, 1, 1, 2, ['d', 1.25], ['+', 0, 4, '{} pingos por mancha'], '8142001818004281', 'Faz cada mancha soltar pingos que ferem as outras ao estourar.');
  no('forca', 'pingos', 'Mais pingos', 2, -3, 'espirro', P, 0.9, 2.22, 4, 4, ['d', 1.08], ['+', 4, 1, '{} pingos por mancha'], '081C1C48E2E74200', 'Aumenta os pingos que cada mancha solta.');
  no('forca', 'pingo2', 'Pingo grosso', 3, -3, 'pingos', P, 0.9, 2.22, 6, 6, ['d', 1.1], ['+', 50, 20, '{}% da força da pincelada'], '183C3C7EFFFF7E3C', 'Aumenta a força dos pingos, que passam a atravessar uma mancha.');
  // ---- Tintas: uma por quadro vencido
  no('ferramentas', 'luz', 'Segunda luz', 0, 3.25, 'forca', T, 1, 1, 1, 2, ['d', 1.4], ['+', 0, 1, '{} luz'], 'FC84849FF111111F', 'Solta uma luz que persegue e fere manchas sozinha.');
  no('ferramentas', 'luzforte', 'Luz forte', 0, 4.25, 'luz', P, 0.9, 1.99, 6, 2, ['d', 1.07], ['+', 30, 12, '{}% da força da pincelada'], 'FFFFC3C3C3C3FFFF', 'Aumenta a força das luzes.');
  no('ferramentas', 'luzligeira', 'Luz ligeira', 0, 5.25, 'luzforte', P, 0.9, 1.99, 5, 3, ['d', 1.06], ['x', 100, 1.2, '+{}% de velocidade'], '88CC66333366CC88', 'Aumenta a velocidade das luzes.');
  no('ferramentas', 'luz3', 'Outras luzes', 0, 6.25, 'luzligeira', A, 27, 2, 2, 4, ['d', 1.2], ['+', 1, 1, '{} luz|{} luzes'], 'E0A0E70577507000', 'Aumenta a quantidade de luzes.');

  no('ferramentas', 'mare', 'Tambor', -1.5, 3.25, 'luz', T, 1, 1, 1, 3, ['d', 1.45], ['+', 0, 1, '{} pancada a cada 8 batidas'], '42247E81FFA5DB7E', 'Toca um tambor que fere as manchas em volta do pincel.');
  no('ferramentas', 'sal', 'Fundo limpo', -1.5, 4.25, 'mare', P, 1, 2.11, 5, 3, ['d', 1.09], ['+', 0, 20, '+{}% de dano'], '183C3C1800FF81FF', 'Aumenta o dano em manchas que estão sobre a pintura limpa.');
  no('ferramentas', 'cheia', 'Tambor grande', -1.5, 5.25, 'sal', P, 0.8, 1.99, 6, 3, ['d', 1.08], ['+', 100, 40, '+{}% de força'], '3CC381FFA5DBFF7E', 'Aumenta a força e o alcance do tambor.');
  no('ferramentas', 'ressaca', 'Rufo', -1.5, 6.25, 'cheia', A, 16, 1.8, 2, 3, ['d', 1.14], ['+', 8, -2, 'uma pancada a cada {} batidas'], '996624007EFFA57E', 'Diminui o tempo entre as pancadas do tambor.');
  no('pigmento', 'rede', 'Rede', 4, -1, 'veio', P, 1, 2.11, 5, 3, ['g', 1.07], ['+', 100, 25, '+{}% de pigmento'], '925A245A925A2418', 'Aumenta o pigmento quando você estoura três manchas ou mais de uma vez.');

  no('ferramentas', 'vela', 'Vela', 1.5, 3.25, 'luz', T, 1, 1, 1, 4, ['d', 1.45], ['+', 0, 1, '{} vela acesa'], '101818003C3C3C7E', 'Acende uma vela que fere manchas onde o pincel fica parado.');
  no('ferramentas', 'pavio', 'Pavio', 1.5, 4.25, 'vela', P, 0.8, 1.99, 5, 4, ['d', 1.07], ['+', 4, 1, '{} s acesa'], '7E4224181824427E', 'Aumenta o tempo que a vela fica acesa.');
  no('ferramentas', 'chama', 'Chama', 1.5, 5.25, 'pavio', P, 0.8, 1.99, 6, 4, ['d', 1.09], ['+', 50, 15, '{}% da força da pincelada'], '1018383C7E6E663C', 'Aumenta a força e o alcance da vela.');
  no('ferramentas', 'procissao', 'Procissão', 1.5, 6.25, 'chama', A, 27, 1.7, 3, 4, ['d', 1.15], ['+', 1, 1, '{} vela|{} velas'], '44440066666666FF', 'Aumenta a quantidade de velas acesas ao mesmo tempo.');
  no('pigmento', 'benta', 'Água benta', 5, -1, 'rede', P, 1, 2.11, 5, 4, ['g', 1.07], ['+', 0, 200, '{}% de uma mancha'], '10386CC66C6C7C38', 'Cada gota de solvente dá pigmento, em % do que rende uma mancha.');

  no('ferramentas', 'pendulo', 'Pêndulo', -3, 3.25, 'mare', T, 1, 1, 1, 5, ['d', 1.45], ['+', 0, 1, '{} peso'], 'FF10100808040E0E', 'Solta um peso que gira em volta do pincel e fere as manchas.');
  no('ferramentas', 'peso', 'Peso', -3, 4.25, 'pendulo', P, 0.8, 1.99, 8, 5, ['d', 1.1], ['+', 60, 15, '{}% da força da pincelada'], '1824187EFFFFFF7E', 'Aumenta a força do pêndulo.');
  no('ferramentas', 'corda', 'Corda longa', -3, 5.25, 'peso', P, 0.8, 1.99, 5, 5, ['d', 1.08], ['x', 100, 1.12, '+{}% de alcance'], '1008100810081C1C', 'Aumenta o alcance do pêndulo.');
  no('ferramentas', 'dois', 'Dois balanços', -3, 6.25, 'corda', A, 114, 1, 1, 5, ['d', 1.25], ['+', 1, 1, '{} peso|{} pesos'], 'FF2424424281C3C3', 'Aumenta a quantidade de pesos do pêndulo.');
  no('pigmento', 'impulso', 'Impulso', 6, -1, 'benta', P, 1, 2.11, 5, 5, ['g', 1.08], ['+', 0, 12, '+{}% de pigmento'], '080C0EFFFF0E0C08', 'Aumenta o pigmento das manchas estouradas com o pincel em movimento.');

  no('ferramentas', 'giz', 'Giz', 3, 3.25, 'vela', T, 1, 1, 1, 6, ['d', 1.45], ['+', 0, 1, '{} risco'], '060F1E3C78F06000', 'Deixa atrás do pincel um risco que fere as manchas.');
  no('ferramentas', 'gizgrosso', 'Giz grosso', 3, 4.25, 'giz', P, 0.8, 1.99, 8, 6, ['d', 1.1], ['+', 25, 8, '{}% da força da pincelada'], 'FF00FFFF00FFFFFF', 'Aumenta a força e a largura do risco de giz.');
  no('ferramentas', 'traco', 'Traço longo', 3, 5.25, 'gizgrosso', P, 0.8, 1.99, 5, 6, ['d', 1.08], ['+', 1.5, .5, '{} s no quadro'], '609091090A040000', 'Aumenta o tempo que o risco de giz fica no quadro.');
  no('ferramentas', 'fila', 'Fila', 3, 6.25, 'traco', A, 171, 1, 1, 6, ['d', 1.25], ['+', 0, 25, '{}% do dano'], '0000DBFFDB000000', 'Repassa parte do dano para as outras manchas do mesmo tipo.');
  no('pigmento', 'recreio', 'Recreio', 5, 0, 'chamariz', P, 1.2, 2.72, 3, 6, ['g', 1.1], ['+', 0, 1, '{} a cada 5 ondas'], '183C3C3C7EFF0018', 'Traz ondas mais fáceis, que rendem mais pigmento.');

  no('ferramentas', 'par', 'Par', -4.5, 3.25, 'pendulo', T, 1, 1, 1, 7, ['d', 1.5], ['+', 0, 50, '{}% da força da pincelada'], 'F09090F00F09090F', 'Cria um segundo pincel, que espelha o seu do outro lado do quadro.');
  no('ferramentas', 'passo', 'Passo junto', -4.5, 4.25, 'par', P, 0.8, 1.99, 8, 7, ['d', 1.1], ['+', 50, 10, '{}% da força da pincelada'], '60F0F0660F0F0600', 'Aumenta a força do segundo pincel.');
  no('ferramentas', 'giro', 'Giro', -4.5, 5.25, 'passo', A, 247, 1, 1, 7, ['d', 1.25], ['+', 0, 1, '{} giro por encontro'], '3C4299A5A19E403E', 'Fere as manchas em volta quando os dois pincéis se encontram.');
  no('pigmento', 'salao', 'Salão cheio', 4, 1, 'nuvem', P, 1, 2.22, 5, 7, ['n', 1.12], ['+', 100, 15, '+{}% de manchas'], '6C6C00DBDB006C6C', 'Aumenta a quantidade de manchas por onda.');

  no('ferramentas', 'trilho', 'Trilho', 4.5, 3.25, 'giz', T, 1, 1, 1, 8, ['d', 1.5], ['+', 0, 1, '{} trem por compasso'], '24FF2424FF2424FF', 'Solta um trem que cruza o quadro na altura do pincel e fere as manchas.');
  no('ferramentas', 'locomotiva', 'Locomotiva', 4.5, 4.25, 'trilho', P, 0.8, 1.99, 10, 8, ['d', 1.1], ['+', 80, 20, '{}% da força da pincelada'], '07E547FFFFFF6666', 'Aumenta a força do trem.');
  no('ferramentas', 'dupla', 'Via dupla', 4.5, 6.25, 'apito', A, 323, 1, 1, 8, ['d', 1.25], ['+', 1, 1, '{} trem por compasso|{} trens por compasso'], 'E7A5E7A5E7A5E7A5', 'Solta mais um trem, que cruza o quadro de cima a baixo.');
  no('ferramentas', 'apito', 'Apito', 4.5, 5.25, 'locomotiva', A, 114, 1.5, 3, 8, ['d', 1.08], ['+', 0, 1, '{} s a cada 16 batidas'], '003FFFDCDC780000', 'Faz todas as manchas pararem por um tempo.');
  no('ferramentas', 'bagagem', 'Bagagem', 6, 6.25, 'dupla', P, 1, 1.77, 8, 8, ['g', 1.09], ['+', 0, 2, '+{}% por onda'], '3C24FFDBDBDBFF00', 'Aumenta o pigmento do fim da rodada a cada onda alcançada.');

  no('ferramentas', 'cantiga', 'Cantiga', -6, 3.25, 'par', T, 1, 1, 1, 9, ['d', 1.5], ['+', 0, 1, '{} nota por batida'], '0F0909093B7B3200', 'Com o pincel sobre a pintura limpa, solta notas que perseguem e ferem manchas.');
  no('ferramentas', 'voz', 'Voz', -6, 4.25, 'cantiga', P, 0.5, 1.67, 10, 9, ['d', 1.1], ['+', 60, 15, '{}% da força da pincelada'], '1132F4F4F4F43211', 'Aumenta a força das notas.');
  no('ferramentas', 'colo', 'Colo', -6, 5.25, 'voz', P, 0.5, 1.67, 6, 9, ['t', 1], ['+', 0, 10, '{}% mais lentas'], '00181881C37E3C00', 'Deixa mais lentas as manchas perto do pincel.');
  no('ferramentas', 'refrao', 'Refrão', -6, 6.25, 'colo', A, 418, 1, 1, 9, ['d', 1.25], ['+', 1, 1, '{} batida por nota|{} batidas por nota'], '0B0B2B0B2B0B0B0B', 'Aumenta quantas vezes cada nota bate.');
  no('pigmento', 'manta', 'Manta', 6, 0, 'recreio', P, 0.6, 1.67, 8, 9, ['g', 1.09], ['+', 0, 20, '+{}% de pigmento'], 'FFAAD5AAD5AAFFAA', 'Aumenta o pigmento das manchas estouradas sobre a pintura limpa.');

  no('ferramentas', 'obra', 'Obra inteira', 6, 3.25, 'trilho', T, 1, 1, 1, 10, ['d', 1.6], ['+', 0, 1, '{} vez a cada 4 compassos'], 'FF81BDA5A5BD81FF', 'Faz todas as suas ferramentas baterem ao mesmo tempo.');
  no('ferramentas', 'poucos', 'Aos poucos', 6, 4.25, 'obra', P, 0.35, 1.21, 20, 10, ['d', 1.1], ['x', 100, 1.1, '+{}% nos dois'], '03030F0F3F3FFFFF', 'Aumenta a força da pincelada e o pigmento que você ganha. Cada nível também aumenta a área do pincel em 3%.');
})();
var POR_ID = {};
ARVORE.forEach(function (u) { POR_ID[u.id] = u; });
