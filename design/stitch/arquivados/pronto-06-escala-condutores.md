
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
# Prompt 6 — Preferências: escala de condutores


Desenhe **uma única tela**: o painel de Preferências do AsaasDaily, um app macOS
que conduz a reunião diária de um time de engenharia, mostrando a aba **Escala**.

Uma tela, nos dois temas. Não crie fluxo nem telas vizinhas.

## Quadro

Janela de preferências do macOS, **680 x 620 px**, com barra de título
translúcida e os semáforos. Na barra de título, uma toolbar de abas no estilo
nativo de Preferências, com ícone em cima e rótulo embaixo: Conta, Projetos,
Time, **Escala** (selecionada), Aparência.

O conteúdo preenche a janela de borda a borda. Nenhum texto cortado.

## O que esta tela resolve

A condução da daily gira entre as pessoas do time: cada dia alguém diferente
conduz. Hoje essa escala vive numa mensagem fixada no Slack, e o time precisa
voltar lá todo dia. Aqui ela passa a morar no app.

## Estrutura

**Cabeçalho da aba**, dentro do conteúdo:
- Título "Escala de condução" em 17 px semibold.
- Abaixo, em pale-sky-500, 13 px, com quebra em duas linhas: "A condução da daily
  gira na ordem desta lista. Arraste para reordenar. A volta recomeça do topo
  quando todos tiverem conduzido."

**A lista** é o elemento principal e ocupa a maior parte da altura. Caixa com
canto de 10 px, contorno fino em pale-sky-200 (claro) ou branco a 10% (escuro),
fundo levemente recuado. Cada linha tem 48 px de altura, separada por um divisor
fino de largura interna.

Da esquerda para a direita, em cada linha:
1. A alça de arrastar: duas fileiras de três pontos de 2 px, em pale-sky-400,
   com 16 px de largura.
2. O número de ordem em fonte monoespaçada, 13 px, pale-sky-500.
3. Avatar circular de 28 px.
4. O nome da pessoa em 14 px.
5. Na ponta direita, um switch nativo do macOS, pequeno, para a pessoa entrar ou
   sair da escala.

Mostre seis pessoas. A **segunda linha** está em destaque como a vez atual: fundo
em persian-blue-500 a 12%, filete de 3 px na borda esquerda em persian-blue-400,
e, logo depois do nome, uma pílula pequena de 18 px de altura, texto 10 px
semibold maiúsculas, em persian-blue-300 sobre persian-blue-500 a 20%: "HOJE".

A **quinta linha** está com o switch desligado: o avatar, o número e o nome ficam
a 40% de opacidade, e o número de ordem é substituído por um traço. Ela continua
na lista, só não entra na roda.

**Rodapé do conteúdo**, abaixo da lista, uma linha com:
- À esquerda, em pale-sky-500, 12 px: "A ordem recomeça do topo a cada volta.
  Passar a vez troca duas pessoas de lugar só na volta atual."
- À direita, um botão bordered pequeno: "Restaurar ordem".

## Entregue

Tema claro (principal, é como a maioria usa Preferências) e tema escuro.

## Não faça

Não desenhe sidebar de navegação à esquerda: as abas ficam na barra de título,
como manda o padrão do macOS. Não use header de site, breadcrumb nem footer. Não
coloque botão "Salvar" nem "Cancelar": preferências do macOS aplicam na hora. Não
use checkbox no lugar do switch. Não coloque calendário, data nem seletor de dia
da semana: a escala não é por data, é por ordem. Não use emoji nem ícone de
terceiros.
