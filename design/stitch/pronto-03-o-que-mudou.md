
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
# Prompt 3 — O que mudou desde a última daily


Desenhe a tela **"O que mudou"** do AsaasDaily, um app macOS que conduz a reunião
diária de um time de engenharia com os dados do Jira.

## O que esta tela resolve

Antes de a daily começar, o time quer ver num relance o que andou desde a última
vez que se falou. Não é a lista de tudo que está aberto, é só o que se mexeu.
É uma tela de leitura rápida, projetada numa TV ou compartilhada em call, lida
por oito pessoas ao mesmo tempo em menos de um minuto.

## Janela

Janela de app Mac, 1100 x 760 px. Barra de título translúcida com os semáforos.
Nenhuma barra lateral: esta tela ocupa a janela inteira.

## Estrutura

**Topo (faixa de cabeçalho)**
- Título "O que mudou" em SF Pro Display semibold, 28 px.
- Logo abaixo, em pale-sky-500, a frase do período: "desde sexta-feira, 27 de novembro".
- No canto direito do mesmo bloco, um segmented control do macOS com três opções:
  "Desde a última daily" (selecionada), "7 dias", "21 dias".
- Abaixo do segmented control, à direita, um toggle pequeno e discreto:
  "Ocultar movimentos automáticos", ligado por padrão.

**Faixa de números (logo abaixo do cabeçalho)**
Três contadores lado a lado, sem caixa, separados só por espaço. Cada um é um
número grande em SF Pro Display semibold 32 px com um rótulo pequeno embaixo em
pale-sky-500, 12 px, maiúsculas com tracking aberto:
- "9" / AVANÇARAM — número em eucalyptus-500
- "2" / VOLTARAM — número em brink-pink-500
- "3" / ENTRARAM EM REVIEW — número em purple-heart-500

**Corpo (a lista)**
A lista é agrupada **por pessoa**, não por card. Cada grupo tem:
- Um cabeçalho de grupo: avatar circular de 24 px, nome da pessoa em semibold
  15 px, e à direita do nome, em pale-sky-400, a contagem "3 cards".
- Abaixo, as linhas de card daquela pessoa.

Cada **linha de card** é uma faixa horizontal de 56 px de altura, com fundo
levemente destacado (pale-sky-50 no claro, pale-sky-800 no escuro), canto de 8 px,
e por dentro, da esquerda para a direita:

1. Um **indicador de direção**: uma seta pequena dentro de um círculo de 22 px.
   - Avançou: seta para a direita, eucalyptus-500 sobre eucalyptus-100.
   - Voltou: seta para a esquerda, brink-pink-500 sobre brink-pink-100.
   - Lateral (mudou de status sem avançar nem recuar): traço horizontal,
     pale-sky-500 sobre pale-sky-100.
2. A **chave do card** em fonte monoespaçada, 12 px, pale-sky-600. Exemplo: MB-633.
3. O **título do card**, 14 px, uma linha só, cortado com reticências se não couber.
   É o elemento mais largo da linha e o que mais chama atenção depois da seta.
4. A **transição de status**, alinhada à direita: dois chips pequenos com o nome
   do status, separados por uma seta fina. Exemplo: `In Progress → Code Review`.
   O chip de origem é discreto (só contorno, texto em pale-sky-500). O chip de
   destino é preenchido na cor do sinal da direção.
5. O **horário relativo** na ponta direita, 12 px, pale-sky-400. Exemplo: "ontem 16:42".

**Selos adicionais na linha**, quando houver, logo depois do título:
- "voltou e seguiu" — chip pequeno em brink-pink, para o card que recuou em algum
  momento do período mas terminou à frente. É o sinal mais importante da tela:
  não pode sumir no saldo líquido.
- "2 movimentos" — chip neutro em pale-sky, quando a linha resume mais de uma
  transição do mesmo card.

## Densidade e volume (importante)

Com o período "desde a última daily" são tipicamente de **8 a 14 cards**, e isso
precisa caber na janela sem rolagem nenhuma. Projete a densidade para esse caso.

Mas quando a pessoa escolhe "7 dias" o volume vai para **cerca de 70 cards**.
Nesse caso a tela não pode virar uma lista infinita: os grupos por pessoa devem
poder **colapsar**, mostrando o cabeçalho com a contagem e escondendo as linhas.
Desenhe também esse segundo estado, com a maioria dos grupos fechados e um ou dois
abertos, para mostrar como o colapso funciona.

## Estado vazio

Se nada mudou no período, mostre no centro da área de conteúdo um símbolo discreto,
o título "Nada se moveu desde sexta-feira" e, abaixo, em pale-sky-500, a frase
"Os cards continuam onde estavam. A daily segue pelo que cada um tem em mãos."
Nada de ilustração colorida.

## Entregue

Tema claro e tema escuro, nos três estados: lista curta sem rolagem, lista longa
com grupos colapsados, e estado vazio.

## Não faça

Não use cards grandes em grade, não use gráfico de barras nem linha do tempo
visual, não coloque barra de busca, não coloque paginação, não use ícone de
terceiros nem emoji, não desenhe isso como um dashboard de métricas. É uma lista
de leitura, densa e calma.
