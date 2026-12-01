
Você está desenhando uma tela de um **aplicativo nativo de macOS**, não um site.
A ferramenta renderiza em web, mas o resultado precisa parecer um app Mac: nada de
header de site, menu de navegação, hero section, footer, call-to-action ou qualquer
elemento de landing page. A tela vive dentro de uma janela do macOS, com os três
botões de semáforo no canto superior esquerdo e uma barra de título translúcida.

Convenções obrigatórias do macOS:
- Fonte do sistema (SF Pro). Títulos em SF Pro Display, texto em SF Pro Text.
- Cantos arredondados de 10 a 12 px em cartões, 6 a 8 px em botões e campos.
- Superfícies com material translúcido (vibrancy), nunca cor chapada opaca.
- Botão primário preenchido com a cor de acento; os demais são bordered ou plain.
- Densidade de app desktop: informação próxima, sem respiro de página web.
- Suporte a tema claro e escuro: entregue as duas versões.

## Design System: Atlas (Asaas)

A identidade da Asaas é o azul persa. Use a paleta abaixo e nada fora dela.

**Marca**
- persian-blue-500 `#0038E5` — cor de acento, botão primário, seleção
- persian-blue-400 `#1F61FF` — acento em tema escuro, estados de hover
- persian-blue-300 `#488AF5` — destaque suave, links
- persian-blue-50 `#D6EAFF` — fundo de realce no tema claro
- persian-blue-800 `#020C44` — fundo profundo no tema escuro
- persian-blue-900 `#000A2B` — fundo mais profundo no tema escuro

**Neutros (pale-sky)**
- `#FCFCFD` 10 · `#F2F4F7` 50 · `#E5E8EC` 100 · `#D1D6DC` 200 · `#B8C0CB` 300
- `#9AA4B3` 400 · `#7A8696` 500 · `#5E6877` 600 · `#464E5B` 700 · `#2F363F` 800 · `#1D2125` 900

**Semânticos**
- Avanço, sucesso: eucalyptus-500 `#198754`, claro `#D1E7DD`
- Atenção, parado: clementine-400 `#F59E0B`, claro `#FFEFD0`
- Retrocesso, bloqueio: brink-pink-500 `#FF356E`, claro `#FFD7E2`
- Review: purple-heart-500 `#7A16C6`, claro `#E4D0F4`

Tom: premium e sofisticado. Pouca cor, muito espaço negativo, hierarquia por peso
tipográfico e não por caixinha colorida. Nada de gradiente berrante, sombra pesada
ou ilustração genérica. A cor entra como sinal, não como decoração.
# Prompt 2 (refeito) — Modo apresentação


Desenhe **uma única tela**: o modo apresentação do AsaasDaily, um app macOS que
conduz a reunião diária de um time de engenharia com os dados do Jira.

Desenhe só esta tela. Não crie fluxo, não crie telas vizinhas, não crie variações
de navegação. Uma tela, nos dois temas.

## Quadro e preenchimento

Quadro de **1440 x 900 px**.

O fundo preenche o quadro inteiro, de borda a borda. Não deixe faixa preta nem
margem vazia em cima, embaixo ou nas laterais: a tela sangra até o limite dos
1440 x 900.

Respeite uma margem interna de **56 px** em todos os lados. Nenhum texto pode
encostar na borda nem ser cortado.

Não use 1920 x 1080. O app roda em tela cheia de verdade e escala a tipografia
sozinho, então daqui eu preciso da proporção e da composição, não do pixel.

## Mapa vertical (siga estas posições)

Este é o ponto onde a tentativa anterior falhou: o conteúdo ficou todo espremido
no topo e a metade de baixo ficou morta. Use as posições abaixo, medidas a partir
do topo do quadro de 900 px de altura:

| Bloco | Posição |
|---|---|
| Nome do time | linha de base em y = 64 |
| Avatar da pessoa | centro em y = 210 |
| Nome da pessoa | linha de base em y = 325 |
| Contagem de cards | linha de base em y = 365 |
| Pontos de progresso | centro em y = 405 |
| Grade de cards | do y = 450 ao y = 730 |
| Rodapé | centro em y = 845 |

O conjunto precisa ocupar a tela de cima a baixo com equilíbrio. Se sobrar um
bloco grande de vazio em qualquer região, a composição está errada: aumente o
tamanho dos elementos até preencher, nunca empilhe tudo num canto.

## O que esta tela resolve

A daily passa por uma pessoa de cada vez. Esta é a tela que o time inteiro vê
projetada enquanto alguém fala: de quem é a vez e quais cards essa pessoa tem em
aberto no Jira. Oito pessoas leem ao mesmo tempo, às vezes por compartilhamento
de tela em call, então tudo precisa ser grande e legível de longe.

## Blocos

**Topo: não existe barra**
Esta tela não tem header, não tem barra superior, não tem faixa com fundo próprio
e não tem elementos espalhados em cantos opostos. Isso é um app Mac em tela
cheia, não uma página web.

No topo existe **uma única linha**, centralizada, sem nenhum fundo atrás dela: o
nome do time em pale-sky-600, 15 px, peso regular. Exemplo: "Squad Pix &
Checkout". Ele aparece inteiro, discreto, e é só isso. Nenhum outro elemento
ocupa o topo da tela.

Não coloque relógio no canto, não coloque botão de trocar tema, engrenagem, menu,
ícone de fechar nem qualquer controle. A tela não tem botão nenhum.

**A pessoa da vez**
Centralizada na horizontal, é o bloco dominante da tela.
- Avatar circular de 104 px com as iniciais, envolto por um anel fino em
  persian-blue-400 a uma distância de 6 px.
- Nome em SF Pro Display semibold, 46 px, branco no tema escuro.
- Logo abaixo, em pale-sky-400, 17 px: "4 cards em aberto".
- Abaixo da contagem, os **pontos de progresso da rodada**: um ponto por pessoa,
  8 px de diâmetro, espaçados por 14 px, centralizados. Os já passados em
  persian-blue-500 cheio, o atual maior (12 px) com um anel fino ao redor, os que
  faltam em pale-sky-700 vazado.

Os pontos ficam aqui, junto da pessoa, e não no topo da tela: eles dizem de quem
é a vez, que é o assunto deste bloco. Separá-los do nome quebra a leitura.

**Os cards**
Uma linha horizontal de 4 cards, centralizada, com 24 px entre eles. Cada card
tem **300 px de largura e 280 px de altura**, canto de 14 px, fundo translúcido
(branco a 5% no tema escuro, pale-sky-50 no claro), contorno de 1 px em branco a
8%, sem sombra pesada. Padding interno de 24 px.

Dentro do card, de cima para baixo, com o status empurrado para a base:
1. Linha superior: a chave em monoespaçada 13 px, pale-sky-500, e, quando houver,
   o selo de alerta alinhado à direita da mesma linha.
2. O título do card, 19 px, peso medium, até quatro linhas, com entrelinha
   confortável. É o elemento dominante do card.
3. Colado na base do card, o status.

**O status (atenção, isto é o que mais errou antes)**
Não use chip preenchido e saturado. Quatro cores chapadas lado a lado parecem
semáforo e destroem o ar sofisticado da tela.

O status é apenas um **ponto de 7 px seguido do nome**, em 14 px medium, sem
fundo, sem borda, sem pílula. O ponto carrega a cor; o texto fica em pale-sky-300
no tema escuro e pale-sky-600 no claro, igual para todos os status.

Cores do ponto: In Progress persian-blue-400 `#1F61FF` · Code Review
purple-heart-400 `#9545D1` · Rollout eucalyptus-400 `#479F76` · Blocked
brink-pink-400 `#FF5D8B` · Backlog pale-sky-500 `#7A8696`.

**Selos de alerta**
Ficam na linha superior do card, alinhados à direita. Altura de 20 px, texto de
11 px semibold, pílula arredondada, fundo bem suave e texto na cor forte da mesma
família. Não mudam a altura do card.

- *Tempo parado*: o número de dias, por exemplo "8 dias". 3 a 5 dias em pale-sky,
  quase invisível; 6 a 9 dias em clementine-700 `#92400E` sobre clementine-100
  `#FFEFD0`; 10 dias ou mais em brink-pink-700 `#992042` sobre brink-pink-100
  `#FFD7E2`.
- *Bloqueio*: nomeia o bloqueador, "travado por MB-412", em brink-pink-700 sobre
  brink-pink-100, com um pequeno elo de corrente antes do texto.

Na linha de 4 cards mostre: um sem selo, um com "8 dias", um com "14 dias" e um
com o selo de bloqueio.

**Rodapé**
Uma única linha centralizada, discreta, em pale-sky-600, 13 px, reunindo o tempo
decorrido e as teclas:

`06:12 · espaço para o próximo · esc para sair`

O tempo vem primeiro, em fonte monoespaçada; o resto em fonte normal. Os três
pedaços são separados por um ponto médio com espaço dos dois lados. Nada de
botão, nada de fundo atrás da linha.

## Conteúdo de exemplo

Pessoa: Beatriz. Time: Squad Pix & Checkout. Tempo: 06:12. Oito pontos de
progresso, o quarto sendo o atual.

Títulos de card curtos o bastante para caber sem reticências, no máximo quatro
linhas cada:
- CHK-312 · "Atualizar o payload do webhook de expiração" · In Progress
- PIX-1042 · "Mapear requisitos da devolução instantânea" · Code Review · 8 dias
- PIX-970 · "Transbordo automático para a fila secundária" · Rollout · 14 dias
- PIX-892 · "Reduzir latência do mTLS com o autorizador" · Blocked · travado por MB-412

## Entregue

Tema escuro (principal) e tema claro. Só esta tela, nos dois temas.

## Não faça

Não deixe metade da tela vazia. Não corte texto nas bordas. Não desenhe barra superior,
header, faixa com fundo próprio nem elementos espalhados em cantos opostos no
topo. Não acrescente botão de tema, engrenagem, menu ou qualquer controle. Não use barra lateral com a lista
de pessoas: aqui existe uma pessoa só. Não use chip de status preenchido e
saturado. Não coloque gráfico, métrica, porcentagem nem barra de progresso. Não
use emoji nem ícone de terceiros. Não desenhe um board de kanban: as colunas não
aparecem, só os cards de uma pessoa.
