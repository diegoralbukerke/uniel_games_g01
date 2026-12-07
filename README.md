# Uniel Games G01

Jogos de Roblox da Uniel Games, montados no Roblox Studio (conta KerkeGames).

| Pasta | Jogo | Situação |
| --- | --- | --- |
| `jogo-dos-ovos/` | Jogo de roubar ovos (nome definitivo a escolher) | v2 em desenvolvimento |
| `escape-the-avalanche/` | Escape the Avalanche for Gifts | Publicado (16+) |

## Como os scripts entram no Studio

Cada jogo tem 3 scripts em `src/`: um ModuleScript de configuração (ReplicatedStorage),
um Script do servidor (ServerScriptService) e um LocalScript de interface
(StarterPlayer › StarterPlayerScripts). O mapa é construído pelo próprio código.

Para colar tudo de uma vez pela barra de comandos do Studio:

```
python tools/studio_cmd.py jogo-dos-ovos
```

Isso gera `jogo-dos-ovos/build/cmd_*.txt`. Cole cada arquivo, em ordem, na barra de
comandos (Janela › Barra de comandos) e clique em Executar.

## Documentos

- `docs/backlog.md` — backlog da v2 do jogo dos ovos
- `docs/analise-steal-an-egg.md` — o que foi observado no jogo de referência
