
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
# Prompt 4 — Resumo ao final da daily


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
