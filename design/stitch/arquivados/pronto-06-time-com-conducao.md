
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
# Prompt 6 — Preferências: aba Time com a ordem de condução


Desenhe **uma única tela**: o painel de Preferências do AsaasDaily, um app macOS
que conduz a reunião diária de um time de engenharia, mostrando a aba **Time**.

Uma tela, nos dois temas. Não crie fluxo nem telas vizinhas.

Esta tela já existe e está quase certa. O que você vai fazer é acrescentar uma
informação à lista que já está lá, mantendo todo o resto como está.

## Quadro

Janela de preferências do macOS, **720 x 640 px**, com barra de título
translúcida, os três semáforos no canto superior esquerdo e o título
"Configurações" centralizado nela.

Abaixo da barra de título, a fileira de abas no estilo nativo de Preferências,
centralizada, com ícone em cima e rótulo embaixo: **Conta**, **Projetos**,
**Time**. A aba Time está selecionada, com fundo arredondado em persian-blue-500
a 15% e rótulo em persian-blue-300. Três abas, só essas.

O conteúdo preenche a janela de borda a borda. Nenhum texto cortado.

## Faixa informativa

Logo abaixo das abas, uma faixa fina de 48 px com fundo levemente destacado, um
ícone de informação em círculo à esquerda em pale-sky-500, e o texto em
pale-sky-300, 13 px:

"A lista traz quem é responsável por um card em aberto nos projetos escolhidos.
A ordem define quem conduz a daily: arraste para mudar."

## A lista

Ocupa toda a altura restante até o rodapé. Linhas de 92 px de altura, separadas
por um divisor fino que vai de borda a borda.

Em cada linha, da esquerda para a direita:

1. **Alça de arrastar**: duas fileiras de três pontos de 2 px em pale-sky-600,
   num bloco de 16 px de largura, com 16 px de margem à esquerda. Discreta.
2. **Checkbox** quadrado do macOS, marcado, em persian-blue-500.
3. **Número de ordem de condução** em fonte monoespaçada, 15 px, pale-sky-500,
   num bloco de largura fixa para os números ficarem alinhados entre as linhas.
4. **Avatar** circular de 46 px com as iniciais, cada pessoa com uma cor de fundo
   diferente, escura e dessaturada, com as iniciais em branco.
5. **Nome** em 17 px semibold, branco no tema escuro, e abaixo o **apelido** em
   14 px, pale-sky-500, prefixado por arroba. Exemplo: "Beatriz de Souza" e
   "@beatriz.souza".

Nada na borda direita das linhas: não coloque contadores, badges numéricos
coloridos nem qualquer indicador ali. A direita da linha fica vazia.

**A pessoa que conduz hoje** recebe destaque: fundo da linha em persian-blue-500
a 12%, um filete de 3 px na borda esquerda em persian-blue-400, e, logo depois do
nome, na mesma linha, uma pílula pequena de 18 px de altura, texto de 10 px
semibold em maiúsculas com tracking aberto, em persian-blue-300 sobre
persian-blue-500 a 22%: "CONDUZ HOJE".

Use a **segunda pessoa** da lista como a que conduz hoje.

**Uma pessoa fora da condução**: use a última da lista. O checkbox dela continua
marcado, porque ela participa da daily normalmente, mas ela não entra no rodízio.
Nela, o número de ordem é substituído por um traço em pale-sky-700 e a alça de
arrastar não aparece. Nome e avatar continuam com opacidade normal: ela não está
desativada, só não conduz.

Mostre seis pessoas, com estes nomes e apelidos:
Beatriz de Souza @beatriz.souza · Gabriel Mendes @gabriel · Mariana Alcantara
@mari.alcantara · Lucas Ferraz @lucasf · Camila Duarte @camila.d · Rodrigo
Takahashi @takahashi.

## Rodapé

Uma faixa na base, separada por um divisor, com 64 px de altura:
- À esquerda, em pale-sky-400, 15 px: "14 na daily".
- À direita, um botão bordered com um ícone de seta circular antes do texto:
  "Buscar do Jira".

## Entregue

Tema escuro (principal) e tema claro.

## Não faça

Não crie uma aba nova para a escala de condução: ela vive dentro desta lista.
Não desenhe sidebar de navegação à esquerda. Não coloque badges numéricos
coloridos na direita das linhas. Não coloque botão "Salvar" nem "Cancelar":
preferências do macOS aplicam na hora. Não coloque calendário, data nem seletor
de dia da semana: a condução é por ordem, não por data. Não use emoji nem ícone
de terceiros. Não use header de site, breadcrumb nem footer de página web.
