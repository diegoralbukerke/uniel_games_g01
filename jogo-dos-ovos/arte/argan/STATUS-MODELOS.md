# Controle de produção 3D — Argan

Atualização: 08/12/2026, 07h10 (Brasília).

**Lançamento: 5 níveis. Expansão: níveis 06–11.**

| Nível | Guardião | Concept art no GitHub | Modelo 3D (FBX) no GitHub | Triângulos | Rig / animações | Importado no Roblox | Teste celular |
|---|---|---|---|---|---|---|---|
| 01 | [Kenzuro](nivel-01-kenzuro/guardiao/) | ✅ turnaround + frente/verso | ✅ | 14.772 | ✅ 65 ossos · 8 animações (com idle) | ✅ Studio, **animado** (boxe/andar/correr/ataque/derrota) | Pendente |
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
4. **Roblox:** arquivo atual `Jogo dos Ovos v3Jogo dos Ovos v4.rbxl` (o nome saiu assim ao salvar; renomear para `Jogo dos Ovos v4.rbxl`), pasta `ReplicatedStorage.ArganModels`. **Kenzuro animado (08/12/2026):** veio pela Tripo DCC Bridge (Send to Roblox Studio, FBX, textura 1k, In Place) e as 4 animações foram publicadas pelo Editor de Animação: postura de boxe (= ataque) `81564974143962`, andar `82498610425351`, correr `133162440787594`, derrota `76041876638224`; a "parado" original `83718025991278` ficou sem uso. IDs em `EggConfig.GuardAnims`; as animações tocam no cliente (`GuardianAnim`, pré-carregadas para não piscar a pose em T) e o servidor só troca o atributo `GAnim` do modelo. O guardião só persegue dentro do próprio bioma: ao sair dele (ex.: entrar na **Free Zone**, a área das bases) ele desiste e volta andando. O modelo estático antigo ficou em `ServerStorage.Kenzuro_Static`. Gorvath e Yukari ainda usam braços abaixados por código e movimento simulado; repetir o mesmo processo para eles. Falta testar no celular.

## Observação sobre o ZIP "Guardiao_01 - Kenzuro"

O ZIP com esse nome continha quatro vistas PNG de **Gorvath** (sem FBX). Elas foram salvas como referências de Gorvath (`nivel-02-gorvath/guardiao/frente.png`, `esquerda.png`, `direita.png`, `verso.png`). O modelo correto de Kenzuro veio no ZIP *chicken_warrior_3d_model*.

## Convenção de armazenamento

Cada nível utiliza `guardiao/modelo-3d/` para o FBX e as texturas originais (pasta `.fbm` com o mesmo nome do FBX — não renomear um sem o outro). O diretório `guardiao/` contém as concept arts e vistas (`concept-art.png`, `frente.png`, `esquerda.png`, `direita.png`, `verso.png`). Ovos ficam em `ovo/`; futuramente, `criaturas/evolucao-01/` a `evolucao-05/`.

Atualizar esta tabela somente após confirmar cada etapa: recebimento, versionamento, rig, otimização e teste de importação/execução em celular. Recebido não significa pronto para publicação.

## Esteiras (12/12/2026)

Referências 2D: `Downloads/esteira/UNIEL_Argan_Esteiras_01_a_10_Tripo` (PC do Diego). Modelos 3D da Tripo enviados pelo DCC Bridge para `ReplicatedStorage.ArganModels.Treadmills`:

| Faixa (níveis) | Esteira | Modelo Tripo | No jogo |
|---|---|---|---|
| 1 (1–10) | 04 Básica | treadmill laranja/cinza (3d96b512) | ✅ `Tread1` |
| 2 (11–20) | 05 Esportiva | futuristic treadmill (e9c0aef2) | ✅ `Tread2` |
| 3–10 (21–100) | 06 Profissional … 10 Mítica | Pendente | usa `Tread2` com brilho na cor da faixa |

As três de madeira (01 Improvisada, 02 Rústica, 03 Artesanal) saíram do jogo por decisão do Diego (12/12): ficaram em `ArganModels.TreadmillsUnused`. Cada modelo tem o atributo `DeckFrac` (altura do piso ÷ altura do modelo, medida por raycast; ~0,235) para a lona invisível ficar na altura do piso.

Para adicionar as próximas: enviar pela Tripo, renomear para `Tread3`…`Tread10` e definir `DeckFrac` dentro da pasta; o código pega sozinho.
