# Prompt 4 — Resumo ao final da daily

> Cole o `_contexto.md` antes deste texto.

Desenhe a tela de **encerramento** do AsaasDaily, um app macOS que conduz a reunião
diária de um time de engenharia com os dados do Jira.

## O que esta tela resolve

A daily passa por cada pessoa em sequência. Quando a última termina de falar, em
vez de o app simplesmente voltar ao estado inicial, esta tela aparece: fecha a
reunião e devolve ao time, em três números, o que aconteceu enquanto eles falavam.
É a última coisa que todo mundo vê antes de sair da call, e por isso ela precisa
ter um ar de conclusão, quase cerimonial.

É uma tela deliberadamente curta. Tem pouco conteúdo e isso é a intenção: o que
sustenta a composição é o espaço vazio, não o preenchimento. Resista a adicionar
blocos para ocupar a tela.

## Janela

Quadro de 1440 x 900 px, proporção de tela cheia de um MacBook.

O fundo preenche o quadro inteiro, de borda a borda: nada de faixa preta em cima
ou embaixo. Respeite uma margem interna de 56 px e não corte nenhum texto.

Siga estas posições verticais, medidas a partir do topo dos 900 px: o símbolo de
conclusão com centro em y = 250, "Daily encerrada" com linha de base em y = 380,
a legenda da data em y = 420, os três números ocupando de y = 540 a y = 660, e os
botões com centro em y = 790. O conjunto precisa ficar equilibrado na tela
inteira: se sobrar um bloco grande de vazio em qualquer região, aumente os
elementos até preencher, nunca empilhe tudo no topo.

Não acrescente botão de trocar tema, engrenagem, menu nem qualquer controle além
dos dois botões descritos. O app roda em tela cheia de
verdade e escala a tipografia sozinho, então o que importa aqui é a proporção e o
equilíbrio, não o tamanho absoluto.

Fundo em persian-blue-900
`#000A2B` com um brilho radial muito sutil em persian-blue-500 atrás do centro.
A versão clara usa fundo pale-sky-10 `#FCFCFD` com o mesmo brilho em opacidade
bem baixa. Sem barra de título visível: está em modo apresentação.

## Estrutura

Todo o conteúdo é uma coluna única, centralizada na horizontal e também na
vertical. O conjunto ocupa pouco mais de um terço da altura da tela, com o resto
sendo respiro acima e abaixo.

**1. Coroamento**
- Um símbolo de conclusão discreto, desenhado como um círculo fino em
  persian-blue-300 com um check dentro. Diâmetro 64 px, traço de 2 px. Sem
  preenchimento, sem sombra.
- "Daily encerrada" em SF Pro Display, 44 px, semibold.
- Abaixo, em pale-sky-400, 18 px: "segunda-feira, 30 de novembro · 11 minutos · 8 pessoas".

**2. Três números**
Faixa horizontal centralizada, com bastante distância do bloco acima. Número
grande em SF Pro Display semibold 48 px, rótulo pequeno embaixo em maiúsculas,
13 px, com tracking aberto, em pale-sky-500. Espaçados com generosidade, sem
caixa nem divisória entre eles.
- "9" / CARDS ANDARAM — eucalyptus-400 `#479F76`
- "2" / VOLTARAM ATRÁS — brink-pink-400 `#FF5D8B`
- "3" / ENTRARAM EM REVIEW — purple-heart-400 `#9545D1`

**3. Ações**
Dois botões lado a lado, controlSize grande, bem abaixo dos números:
- "Copiar resumo" — botão bordered, discreto.
- "Encerrar" — botão preenchido em persian-blue-500, é o primário.
Abaixo deles, em pale-sky-600, 12 px, a dica de teclado: "esc para sair".

## Entregue

Tema escuro (principal) e tema claro.

## Não faça

Não use confete, troféu, foguete, emoji nem qualquer celebração visual: é o fim de
uma reunião de trabalho, não a conclusão de um jogo. Não acrescente painel de
pendências, lista de assuntos, próximos passos ou qualquer bloco de texto além do
descrito. Não encha de métricas: três números bastam, não invente um quarto. Não
coloque gráfico nem linha do tempo. Não repita a lista dos cards, isso já foi visto
durante a rodada. Não coloque avatar do time em grade.
