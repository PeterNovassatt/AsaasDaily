# Tokens extraídos das telas do Stitch

Valores lidos das duas telas de especificação do Atlas Design System
(claro e escuro) entregues pelo Stitch. Esta é a fonte de verdade para
a implementação das telas; o que o Stitch desenhar diferente disto é
desvio, não token novo.

Janela: 1440x900. Grade: 10px / 11px. Coluna do quadro: 280px.
Barra lateral: 260px.

## Superfícies

| Camada | Escuro | Claro |
| --- | --- | --- |
| 0 · Janela | `#000A2B` | `#F8FAFC` |
| 1 · Lateral | `#020C44` @ 85% + blur 24 | `#FFFFFF` @ 88% + blur 24 |
| 2 · Card | branco @ 5%, borda branco @ 10% | `#FFFFFF`, borda `#E2E8F0` |
| 3 · Hover / ativo | branco @ 8%, borda branco @ 10% | `#F1F5F9`, borda `#CBD5E1` |

Nenhuma superfície é tingida com cor de status. Sem sombra projetada e sem
gradiente: a hierarquia vem da camada.

## Texto

| Papel | Escuro | Claro |
| --- | --- | --- |
| Primário | `#FCFCFD` | `#0F172A` |
| Secundário | `#B8C0CB` | `#475569` |
| Terciário | `#7A8696` | `#64748B` |

## Destaque

Escuro `#488AF5` · Claro `#1F61FF`. Só em linha selecionada, botão primário
e anel de progresso. Nunca decorativo.

## Status (11)

| Status | Escuro | Claro |
| --- | --- | --- |
| Backlog | `#9AA4B3` | `#64748B` |
| In Refinement | `#AF73DD` | `#8B5CF6` |
| In Preparation | `#70BCBA` | `#0D9488` |
| Prioritized | `#FF86A8` | `#EC4899` |
| To Do | `#488AF5` | `#1F61FF` |
| In Progress | `#75B798` | `#10B981` |
| Code Review | `#EDA268` | `#F97316` |
| Product Review | `#E8B2F6` | `#C026D3` |
| Rollout | `#BBD983` | `#84CC16` |
| Blocked | `#EA868F` | `#EF4444` |
| Trigger (card estrela) | `#FDB246` | `#F59E0B` |

Pílula de status: preenchimento da cor a 12%, texto na cor cheia.
Borda de 1px só em bloqueado e em card-gatilho.

## Tipografia (SF Pro)

| Papel | Tamanho / peso | Onde |
| --- | --- | --- |
| Large Title | 24 / 600 | nome de quem fala, título do quadro |
| Title | 17 / 600 | títulos de modal e de janela |
| Headline | 14 / 600 | rótulos de botão e de ação |
| Body | 13 / 400 | título de card (até 3 linhas) |
| Secondary | 11 / 500 | sobretítulos, chaves do Jira, horários |
