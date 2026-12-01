# Prompt 5 — Home com o condutor do dia

> Cole o `_contexto.md` antes deste texto.

Desenhe **uma única tela**: a tela principal do AsaasDaily, um app macOS que
conduz a reunião diária de um time de engenharia com os dados do Jira.

Uma tela, nos dois temas. Não crie fluxo nem telas vizinhas.

## Quadro e preenchimento

Janela de app Mac de **1280 x 800 px**, com barra de título translúcida e os três
botões de semáforo no canto superior esquerdo.

O conteúdo preenche a janela inteira, de borda a borda, sem faixa vazia em cima
ou embaixo. Nenhum texto pode ser cortado. Não há rolagem na coluna da direita.

## O que esta tela resolve

Antes de a daily começar, esta é a tela que o time olha. Ela responde duas
perguntas: **quem conduz a reunião hoje** e **quem já falou**.

A segunda pergunta o app já resolvia. A primeira é nova e é o motivo deste
desenho: hoje os times guardam a escala de condutores numa mensagem fixada no
Slack e precisam voltar lá todo dia para saber de quem é a vez. Essa consulta
tem que morrer aqui.

## Estrutura geral

Duas colunas, no padrão `NavigationSplitView` do macOS:
- Coluna da esquerda (sidebar), 280 px de largura, com material translúcido.
- Coluna da direita (conteúdo), ocupando o resto.

## Coluna da esquerda

**Topo da sidebar: o condutor do dia.** É o bloco mais importante da tela e fica
acima de tudo, separado da lista por um divisor fino.

Um cartão de 248 px de largura e cerca de 150 px de altura, canto de 12 px, fundo
em persian-blue-500 a 10% de opacidade no tema escuro e persian-blue-10 `#F2F5FB`
no claro, com contorno de 1 px em persian-blue-400 a 25%.

Dentro dele, de cima para baixo, alinhado à esquerda com padding de 16 px:
1. O rótulo "CONDUZ HOJE" em 10 px semibold, maiúsculas, tracking aberto, em
   persian-blue-300.
2. Avatar circular de 36 px com as iniciais, e ao lado o nome da pessoa em 18 px
   semibold. Avatar e nome na mesma linha.
3. Uma linha em pale-sky-500, 12 px: "amanhã: Felipe Baltazar".
4. Na base do cartão, um botão pequeno de largura total, estilo bordered,
   altura 26 px, texto de 12 px: "Está ausente? Passar a vez".

**Abaixo do divisor: a fila da daily.** Um cabeçalho de seção em 11 px maiúsculas,
pale-sky-500: "NA RODADA · 3 DE 8". Em seguida, a lista de pessoas, cada linha
com 44 px de altura:
- Avatar circular de 26 px.
- Nome em 14 px.
- À direita, o indicador de estado: quem já falou tem um check fino em
  eucalyptus-400; quem está falando agora tem a linha inteira destacada com fundo
  em persian-blue-500 a 18% e um filete de 3 px na borda esquerda em
  persian-blue-400; quem ainda não falou mostra o número da ordem em pale-sky-600,
  fonte monoespaçada, 12 px.

Mostre oito pessoas, com as três primeiras já com check, a quarta como a atual e
as demais aguardando.

**Base da sidebar**: nada. Não coloque botão de configurações, de atualizar nem
qualquer controle no rodapé da coluna.

## Coluna da direita

Mostra os cards da pessoa selecionada na fila.

**Topo**: o nome da pessoa em 26 px semibold, e abaixo, em pale-sky-500, 13 px,
"4 cards em aberto · atualizado há 2 minutos". À direita, na mesma altura, dois
botões bordered discretos: "Apresentar" e "Próximo". O "Próximo" é o primário,
preenchido em persian-blue-500.

**Corpo**: os cards agrupados por coluna do board. Cada grupo tem um cabeçalho em
11 px maiúsculas, pale-sky-500, com o nome da coluna e a contagem: "CODE REVIEW ·
2". Abaixo, os cards em lista vertical, um por linha, ocupando a largura toda.

Cada card tem 72 px de altura, canto de 10 px, fundo translúcido sutil, e por
dentro: a chave em monoespaçada 12 px pale-sky-500 na linha de cima, com os selos
de alerta à direita quando houver; o título em 15 px medium na linha de baixo.

O status não precisa aparecer dentro do card, já que o card está dentro do grupo
daquele status.

**Selos de alerta**, na linha da chave, à direita: pílula de 20 px de altura,
texto 11 px semibold. "8 dias" em clementine-700 `#92400E` sobre clementine-100
`#FFEFD0`; "14 dias" em brink-pink-700 `#992042` sobre brink-pink-100 `#FFD7E2`;
"travado por MB-412" em brink-pink-700 sobre brink-pink-100, com um pequeno elo
de corrente antes do texto.

Mostre dois grupos: "CODE REVIEW · 2" e "IN PROGRESS · 2".

## Entregue

Tema escuro e tema claro.

## Não faça

Não desenhe header de site, barra de navegação, abas no topo, hero nem footer.
Não coloque botão de trocar tema, engrenagem, menu nem qualquer controle além dos
descritos. Não use chip de status preenchido e saturado. Não coloque gráfico,
métrica de produtividade nem barra de progresso em porcentagem. Não use emoji nem
ícone de terceiros. Não deixe região grande da janela vazia.
