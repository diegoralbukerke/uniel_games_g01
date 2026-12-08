# Controle de produção 3D — Argan

Atualização: 08/12/2026, 00h05 (Brasília).

**Lançamento: 5 níveis. Expansão: níveis 06–11.**

| Nível | Guardião | Concept art no GitHub | Modelo 3D (FBX) no GitHub | Triângulos | Rig / animações | Importado no Roblox | Teste celular |
|---|---|---|---|---|---|---|---|
| 01 | [Kenzuro](nivel-01-kenzuro/guardiao/) | ✅ turnaround + frente/verso | ✅ | 14.772 | ✅ 65 ossos · 8 animações (com idle) | ✅ Studio (preview) | Pendente |
| 02 | [Gorvath](nivel-02-gorvath/guardiao/) | ⚠️ só vistas Tripo (frente/esq./dir./verso) | ✅ | 14.362 | ✅ 65 ossos · 8 animações (com idle) | ✅ Studio (preview) | Pendente |
| 03 | [Yukari](nivel-03-yukari/guardiao/) | ❌ | ✅ | 13.746 | ✅ 65 ossos · 7 animações (com idle) | ✅ Studio (preview) | Pendente |
| 04 | [Torgash](nivel-04-torgash/guardiao/) | ❌ | ✅ | 14.394 | ✅ 65 ossos · 9 animações (com idle) | Não (aguardando) | Pendente |
| 05 | [Zaryon](nivel-05-zaryon/guardiao/) | ❌ | ✅ | 13.406 | ✅ 65 ossos · 8 animações (com idle, sem derrota) | Não (aguardando) | Pendente |
| 06 | [Krozan](nivel-06-krozan/guardiao/) | A produzir | Pendente | — | — | — | — |
| 07 | [Volkar](nivel-07-volkar/guardiao/) | A produzir | Pendente | — | — | — | — |
| 08 | [Aethron](nivel-08-aethron/guardiao/) | A produzir | Pendente | — | — | — | — |
| 09 | [Nyrak](nivel-09-nyrak/guardiao/) | A produzir | Pendente | — | — | — | — |
| 10 | [Aurethor](nivel-10-aurethor/guardiao/) | A produzir | Pendente | — | — | — | — |
| 11 | [Drakyon](nivel-11-drakyon/guardiao/) | A produzir | Pendente | — | — | — | — |

### Ovos

| Nível | Ovo | Concept art | Modelo 3D | Triângulos | Situação |
|---|---|---|---|---|---|
| 01 | [Ovo de Argan](nivel-01-kenzuro/ovo/) | ✅ | ✅ | 14.452 | ✅ No jogo (todos os ninhos e bases) · ⚠️ acima do alvo (~1.500–2.000); perdeu medalhão, borlas e flor |

## Resumo do lançamento (níveis 01–05)

- Modelos 3D no GitHub: **5/5 (100%)** — Kenzuro, Gorvath, Yukari, Torgash e Zaryon.
- Todos os cinco: ~14 mil triângulos, texturas 1024×1024, esqueleto Mixamo de 65 ossos e animação parada (idle) + movimento + ataque + derrota. Dentro do limite do Roblox (~20 mil triângulos por malha).
- Aprovados para produção no Roblox: **0/5** (falta importar e testar no Studio e no celular).

## Pendências

1. **Torgash e Zaryon:** importar no Roblox quando liberado (por decisão de 08/12/2026 ainda não entram no jogo). Zaryon não tem animação de derrota.
2. **Concept arts:** subir `concept-art.png` de Gorvath, Yukari, Torgash e Zaryon.
3. **Ovo de Argan:** refazer a retopologia (~1.500–2.000 triângulos) e, se possível, recuperar os detalhes da frente.
4. **Roblox:** importados em 07/12/2026 no `Jogo dos Ovos v3.rbxl` (pasta `ReplicatedStorage.ArganModels`). Kenzuro, Gorvath e Yukari substituem os cubos das fases 1–3, em pé, com braços abaixados por código e movimento procedural (respirar, correr inclinado, investida, cair derrotado). O ovo substitui as esferas. **As animações da Tripo ainda não tocam**: o importador do Roblox traz só malha e esqueleto; é preciso importar cada animação pelo Editor de Animação e publicar. Falta também testar no celular.

## Observação sobre o ZIP "Guardiao_01 - Kenzuro"

O ZIP com esse nome continha quatro vistas PNG de **Gorvath** (sem FBX). Elas foram salvas como referências de Gorvath (`nivel-02-gorvath/guardiao/frente.png`, `esquerda.png`, `direita.png`, `verso.png`). O modelo correto de Kenzuro veio no ZIP *chicken_warrior_3d_model*.

## Convenção de armazenamento

Cada nível utiliza `guardiao/modelo-3d/` para o FBX e as texturas originais (pasta `.fbm` com o mesmo nome do FBX — não renomear um sem o outro). O diretório `guardiao/` contém as concept arts e vistas (`concept-art.png`, `frente.png`, `esquerda.png`, `direita.png`, `verso.png`). Ovos ficam em `ovo/`; futuramente, `criaturas/evolucao-01/` a `evolucao-05/`.

Atualizar esta tabela somente após confirmar cada etapa: recebimento, versionamento, rig, otimização e teste de importação/execução em celular. Recebido não significa pronto para publicação.
