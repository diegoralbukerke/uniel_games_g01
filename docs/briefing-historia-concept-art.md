# Briefing — História, Storyboard e Concept Art

**Projeto:** jogo de Roblox da Uniel Games (nome provisório: *Jogo dos Ovos*; sugestão em análise: **Nest Raiders**)
**Estúdio / conta:** Uniel Games — KerkeGames
**Data:** 07/12/2026
**Para quem é este arquivo:** uma IA (ou artista) que vai criar a **história**, o **storyboard** e as **concept arts** do jogo. Tudo o que está aqui já existe e funciona no Roblox Studio, salvo onde está escrito "a criar".

---

## 1. O jogo em uma frase

Um jogo de Roblox em que você **treina numa esteira para ficar mais rápido**, atravessa **11 mundos** para **roubar o ovo de cada mundo** (fugindo do guardião ou **derrotando-o com espadas**), **choca os ovos na sua base** para ganhar pets que geram dinheiro, e **defende sua base** dos outros jogadores que querem roubar os seus ovos.

- **Gênero:** "steal / tycoon / simulador de progresso" (inspirado no estilo de jogos como Steal an Egg, mas com identidade e regras próprias).
- **Público:** jogadores de Roblox de 9 a 16 anos, maioria no **celular**.
- **Idioma do jogo:** inglês (o Roblox traduz automaticamente para outros idiomas).
- **Tom:** divertido, colorido, competitivo e leve. Nada de violência realista, sangue ou medo pesado — os guardiões são "chefes" estilizados, quase fofos-bravos.

## 2. Como o jogo funciona hoje (o que já está pronto)

### Loop principal
1. **Esteira (treadmill)** na frente da sua base: você sobe e o personagem **corre sozinho**; a cada passo ganha **Speed**. Pular sai da esteira. A esteira tem **100 níveis** e muda de material a cada 10 níveis: Wood → Iron → Bronze → Silver → Gold → Emerald → Sapphire → Ruby → Diamond → Cosmic.
2. **11 mundos (fases)** enfileirados depois da área das bases. Cada mundo tem **um ninho com um único ovo** e **um guardião** dormindo perto.
3. **Dois jeitos de pegar o ovo:**
   - **Correr:** pegar o ovo e fugir para a base antes que o guardião acorde e te alcance (cada mundo tem uma "velocidade recomendada").
   - **Lutar:** atacar o guardião com espadas. Ele tem barra de vida e revida. Derrotado, fica atordoado ("😵 DEFEATED") por 25 s, dá uma recompensa em dinheiro, e o ovo fica livre.
4. **Base do jogador:** 12 espaços para ovos. O ovo **choca** com o tempo e vira um **pet** que gera **dinheiro por segundo**. Pets podem ser vendidos.
5. **Disputa entre jogadores:** dá para **roubar ovos que estão chocando na base dos outros**, dar **tacada (Bat)** em quem está carregando um ovo para derrubá-lo, e **trancar a própria base** por 60 s (campo de força).
6. **Reset global:** a cada 5 minutos **todos os ovos dos ninhos renascem** — momento de correria.
7. **Loja de armas:** 11 espadas, uma para cada mundo.

### Itens da interface (atuais)
Painel de dinheiro, renda/s, speed e ovo carregado; botões **Treadmill**, **Lock base**, **Slow mode**, **Weapons**; banner "All eggs reset in m:ss"; avisos curtos no topo.

### Visual atual
Tudo feito com peças simples do Roblox (estilo low-poly): pisos coloridos por mundo, árvores/cactos/cristais feitos de formas básicas, morros baixos nas bordas e montanhas distantes no horizonte. **Os guardiões ainda são cubos vermelhos com rosto, os ovos são esferas coloridas e os pets são bolinhas** — é isso que as concept arts vão substituir (os modelos 3D finais serão gerados na Tripo AI a partir das artes).

## 3. Dados do jogo (usar exatamente estes nomes)

### 3.1 Os 11 mundos e seus guardiões

| # | Mundo | Piso / clima atual | Velocidade do guardião | Vida do guardião | Pets do mundo (comum → raro) |
|---|---|---|---|---|---|
| 1 | **Meadow** | grama verde, árvores, flores | lento | 100 | Chick, Bunny, Fox |
| 2 | **Desert** | areia, cactos, dunas | | 350 | Lizard, Camel, Scorpion |
| 3 | **Jungle** | mata fechada, árvores altas | | 1.2K | Parrot, Monkey, Jaguar |
| 4 | **Swamp** | lama, árvores secas, poças, cogumelos | | 4K | Frog, Crocodile, Swamp Serpent |
| 5 | **Ice** | neve, pinheiros, cristais de gelo | | 13K | Seal, Arctic Fox, Snowy Owl |
| 6 | **Crystal** | chão lilás, cristais brilhantes | | 45K | Crystal Bat, Crystal Golem, Prism Fox |
| 7 | **Volcano** | basalto, poças de lava | | 150K | Magma Turtle, Ember Wolf, Fire Griffin |
| 8 | **Storm** | pedra cinza-azulada, para-raios, nuvens escuras | | 500K | Thunderbird, Shock Tiger, Storm Dragon |
| 9 | **Abyss** | escuro, pilares com faixas roxas, rochas flutuantes | | 1.7M | Shadow Squid, Void Spider, Abyss Leviathan |
| 10 | **Celestial** | mármore, colunas com topo dourado, nuvens | | 6M | Pegasus, Unicorn, Celestial Phoenix |
| 11 | **Cosmic** | piso roxo-escuro, planetas, estrelas | muito rápido | 20M | Star Jelly, Nebula Cat, Galaxy Whale |

Os guardiões **ainda não têm nome nem aparência** — **a criar** (ver seção 5).

### 3.2 Raridades (cor do ovo e do brilho)
Common (cinza-claro) · Uncommon (verde) · Rare (azul) · Epic (roxo) · Legendary (dourado) · Mythic (rosa-vermelho). Ovos Legendary e Mythic brilham (neon).

### 3.3 As 11 espadas
Wooden Sword (grátis) · Stone Sword · Bronze Sword · Iron Sword · Silver Sword · Golden Sword · Emerald Sword · Ruby Sword · Diamond Sword · Celestial Sword · Cosmic Sword.

### 3.4 Outros elementos visuais
- **Bat** (taco de madeira para derrubar quem carrega ovo).
- **Esteira** em 10 materiais (seção 2).
- **Base**: deque de madeira com 12 "almofadas" para ovos, placa "Base of [nome]", campo de força vermelho quando trancada.
- **Ninho** central de cada mundo.

## 4. Direção de arte (obrigatória)

- **Estilo:** cartoon estilizado, **low-poly / formas arredondadas**, cores saturadas, silhuetas fortes, leitura fácil numa tela de celular pequena. Referência de sensação: jogos populares de Roblox e mobile casual — **sem copiar** nenhum personagem, logo ou arte existente.
- **Paleta por mundo:** seguir as cores da tabela 3.1 (cada mundo precisa ser reconhecível só pela cor).
- **Guardiões:** grandes (3–4× a altura do jogador), expressivos, mais "chefão engraçado" do que assustador. Têm dois estados: **dormindo (💤)** e **bravo (😡)**, e uma pose de **derrotado (😵)**.
- **Pets:** fofos, proporção chibi (cabeça grande), cada um com um detalhe do mundo de origem (ex.: Ember Wolf com pelo em chamas).
- **Ovos:** cada mundo tem um padrão de casca próprio; a raridade muda a cor/brilho.
- **Restrições:** conteúdo próprio (sem marcas, personagens ou nomes de terceiros), adequado para crianças, sem sangue nem armas de fogo.

## 5. O que pedimos que você crie

### 5.1 História (lore) — a criar
Proposta de ponto de partida (pode melhorar ou substituir, mantendo as mecânicas):

> *Há muito tempo, a Grande Ninhada espalhou seus ovos mágicos por 11 mundos. Cada mundo escolheu um guardião para proteger seu ovo. Hoje, treinadores de toda parte montam suas bases na borda dos mundos, treinam nas esteiras para ficarem rápidos e partem em incursões: alguns correm, outros desafiam os guardiões. Quem juntar os pets mais raros — e defender sua base dos rivais — vira lenda.*

Entregar:
1. **Logline** (1 frase) e **sinopse** (1 parágrafo) em inglês e português.
2. **Lore curta de cada mundo** (2–3 frases) e **nome + personalidade + motivo** de cada um dos **11 guardiões**.
3. **Por que** existe o reset a cada 5 minutos e **por que** os jogadores roubam uns dos outros (explicação divertida dentro da história).
4. **Sugestão de nome final do jogo** (3 opções curtas, em inglês, fáceis de buscar no Roblox) com uma linha de justificativa cada.

### 5.2 Storyboard — a criar
1. **Cutscene de abertura** (até 30 s, **8–12 quadros**): apresenta o mundo, a esteira, um guardião e o ovo.
2. **Onboarding / tutorial** (**6–8 quadros**): primeiro minuto do jogador — esteira → correr até o Meadow → pegar o ovo → fugir do guardião → chocar na base.
3. **Momento "chefe derrotado"** (3–4 quadros).
4. **Trailer do jogo** para a página do Roblox e anúncios (**15–20 s, 8–10 quadros**), começando com um gancho nos 2 primeiros segundos.

Para cada quadro: número, descrição da cena, câmera (plano/ângulo/movimento), texto na tela (em inglês), som/música sugeridos e duração.

### 5.3 Concept arts — a criar (em ordem de prioridade)
1. **Key art / capa** 1920×1080 e **ícone** 512×512 (nome do jogo legível no celular).
2. **11 guardiões** — prancha de cada um com: pose principal, estados dormindo/bravo/derrotado, e **turnaround frente / lado / costas em T-pose ou A-pose, fundo liso, sem sombras fortes** (essas pranchas vão virar modelo 3D na Tripo AI).
3. **6 designs de ovo** (um por raridade) + variação de casca para cada mundo.
4. **33 pets** (pelo menos os Legendary e Mythic primeiro), mesma regra de turnaround.
5. **11 espadas** em uma única prancha, lado a lado, mostrando a progressão de poder.
6. **11 mundos** — uma pintura de ambiente por mundo (16:9), com o ninho no centro e o guardião ao fundo.
7. **Esteira** nos 10 materiais e **base do jogador** (normal e trancada).
8. **Ícones de interface:** dinheiro, speed, ovo, cadeado, espada, tartaruga (slow mode).

### 5.4 Limites técnicos (para os modelos 3D gerados depois)
- Guardiões: até ~15 mil triângulos; pets: 3–5 mil; ovos: ~2 mil; espadas: 1–2 mil.
- Formas simples e silhueta clara (o jogo roda em celular).
- Turnarounds em fundo neutro, personagem inteiro no quadro, sem cortes.

## 6. Formato de entrega
- Um documento com a **história** (seção 5.1) e o **storyboard** (seção 5.2) em tabela.
- As imagens com nome no padrão `tipo_mundo_nome_versao.png` (ex.: `guardian_volcano_v1.png`, `pet_ice_snowy-owl_v1.png`).
- Para cada imagem, o **prompt usado** (para podermos regerar variações).

### Modelo de prompt (inglês) para as artes
```
Stylized low-poly cartoon game character for a Roblox game, [DESCRIÇÃO],
from the [MUNDO] world, color palette [CORES], big readable silhouette,
cute but mischievous boss, full body, front/side/back turnaround, T-pose,
plain light-gray background, soft lighting, no text, original design
```

---
*Fonte: estado do jogo em 07/12/2026. Código em `jogo-dos-ovos/src/` (EggConfig.lua tem todos os números) e backlog em `docs/backlog.md`.*
