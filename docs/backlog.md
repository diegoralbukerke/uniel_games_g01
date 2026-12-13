# Backlog — Jogo de Roubar Ovos (v3)

Versão editável e atualizada: https://claude.ai/artifact/WHUDmirZRoDE5D4XbabGj9

## Sprint 1 — Ovo por fase e esteira (feito no código em 06/12/2026)

- [x] 1 ovo por fase: um ninho por bioma, no centro
- [x] Esteira na base: corre no lugar sobre a lona; nível 1 = +1 por passo
- [x] 100 níveis de esteira (nível 2 = +5 por passo), preço crescente
- [x] Visual da esteira muda a cada 10 níveis (10 materiais)
- [x] Velocidade como atributo salvo; velocidade de andar em escala logarítmica
- [x] Guardiões rebalanceados e placa de velocidade recomendada por fase
- [x] Guardião dormindo (💤) longe do ninho, acorda (😡) 1,5 s após o roubo
- [x] Modo lento

## Sprint 1.5 — Esteira automática e batalha (feito em 07/12/2026, testado no Studio)

- [x] Esteira automática: ao subir na lona o personagem corre sozinho e a velocidade sobe; pular (ou o botão "Sair da esteira") sai
- [x] Dois jeitos de jogar: correr com o ovo ou derrotar o guardião
- [x] Guardião com vida, barra de vida e dano; persegue quem o atacou por 8 s
- [x] Guardião derrotado fica atordoado 25 s (cinza) e dá recompensa; o ovo fica livre
- [x] Menu ⚔️ Armas: 11 espadas (uma por fase, Madeira grátis até Cósmica), comprar e equipar, salvas nos dados; lista com rolagem
- [x] 11 fases com 11 chefes: Prado, Deserto, Selva, Pântano, Gelo, Cristal, Vulcão, Tempestade, Abismo, Celestial, Cósmico (33 tipos de ovo/pet)

## Sprint 1.6 — Inglês e cenário (feito em 07/12/2026)

- [x] Jogo todo em inglês (textos, fases, pets, espadas)
- [x] Cenário leve para celular: iluminação, atmosfera, montanhas no horizonte e enfeites temáticos por fase (~670 peças sem colisão)

## Sprint 2 — Mecânicas do original

- [ ] Teleporte para a base no reset
- [ ] Botão Largar
- [ ] Ganho offline com área de coleta
- [ ] Melhorar o cercado
- [ ] Index de pets com recompensas
- [ ] Fuse Machine
- [ ] Armadilha

## Sprint 3 — Visual e conteúdo

- [ ] Ovos, pets e guardiões 3D (Tripo); pets com tamanho por peso
- [ ] Biomas decorados, base com cercado, efeitos

## Sprint 4 — Monetização e lançamento

- [ ] Ovo limitado por Robux, passes, produtos avulsos, rastros
- [ ] Evento sazonal, nome, ícone e capa
- [ ] Máximo de 6 jogadores, teste com 2 jogadores, publicação

## Sprint 1.7 — guardiões por velocidade (08/12/2026)

- Guardião corre atrás na hora em que o ovo é pego (`GUARD_WAKE_TIME = 0`).
- Ao alcançar quem leva o ovo: toma o ovo de volta, dá 30 de dano e arremessa longe (`GUARD_CATCH_DAMAGE`, `GUARD_CATCH_PUSH`).
- Espadas desligadas nesta versão (`SWORDS_ENABLED = false`): guardiões não podem ser derrotados, botão Weapons escondido.
- Velocidade: jogador começa no nível 1 (`START_SPEED`). Guardião da fase 1 (Kenzuro) no nível 50 (`guardLevel = 50`, mesma escala do jogador); placa mostra "Guardian speed: 50 — you need 51+".
- Esteira: cada ganho solta um "+N 👟" subindo da cabeça.

## Pendente para a próxima alteração

- Trocar o ícone 👹 da mensagem "The guardian took the egg back!" (`EggMain`, função `caught`). Diego não gostou; escolher outro na próxima rodada.
- Paredes laterais fechadas e altas, como na referência `docs/referencias/paredes-fechadas.png`: corredor com paredes sólidas dos dois lados (textura do bioma), borda verde no topo, sem ver o lado de fora; hoje as paredes são invisíveis com morrinhos baixos. O fundo do corredor mostra a próxima área (portal/arco).
- Esteiras: 10 níveis visuais (Wood → Cosmic), cada nível multiplica o ganho de velocidade por 5× (×1, ×5, ×25, ×125, ×625, ×3.125, ×15.625, ×78.125, ×390.625, ×1.953.125). Arte sendo gerada a partir dos prompts de 08/12/2026.

## Sprint 1.8 — velocidade dos guardiões (12/12/2026)

- Todos os 11 guardiões agora usam `guardLevel` (mesma escala de velocidade do jogador; precisa de nível +1 para fugir): 50 · 180 · 11 mil · 210 mil · 1,2 mi · 4,5 mi · 18 mi · 60 mi · 200 mi · 780 mi · 4,9 bi.
- Calibrado com simulação (`sim/guardioes.py`, jogador com ~75% de eficiência) para liberar os biomas em ~4, 10, 20, 35, 55, 85, 125, 180, 270 e 480 min (≈8 h até o último).
- Atenção: se o multiplicador 5× por esteira entrar, recalcular os níveis.
