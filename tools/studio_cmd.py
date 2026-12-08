"""Gera comandos de uma linha para colar na barra de comandos do Roblox Studio.

Cada comando cria (ou substitui) um script com o conteúdo do arquivo .lua.
Scripts grandes são divididos em partes: a primeira cria o script e as
seguintes acrescentam o resto ao Source.

Uso:
    python tools/studio_cmd.py jogo-dos-ovos
Saída: arquivos cmd_*.txt dentro de <jogo>/build/
"""
import pathlib
import sys

# arquivo -> (classe, nome no Studio, pai no Studio)
GAMES = {
    "jogo-dos-ovos": [
        ("EggConfig.lua", "ModuleScript", "EggConfig", "ReplicatedStorage"),
        ("EggMain.server.lua", "Script", "EggMain", "ServerScriptService"),
        ("EggUI.client.lua", "LocalScript", "EggUI", "StarterPlayer.StarterPlayerScripts"),
        ("EggScenery.server.lua", "Script", "EggScenery", "ServerScriptService"),
        ("GuardianAnim.client.lua", "LocalScript", "GuardianAnim", "StarterPlayer.StarterPlayerScripts"),
    ],
    "escape-the-avalanche": [
        ("Config.lua", "ModuleScript", "Config", "ReplicatedStorage"),
        ("Main.server.lua", "Script", "Main", "ServerScriptService"),
        ("UI.client.lua", "LocalScript", "UI", "StarterPlayer.StarterPlayerScripts"),
    ],
}
CHUNK = 14000  # caracteres por comando


def lua_string(text: str) -> str:
    text = text.replace("\r", "").replace("\\", "\\\\").replace('"', '\\"')
    return '"' + text.replace("\n", "\\n").replace("\t", "\\t") + '"'


def split_lines(text: str, size: int):
    parts, cur = [], ""
    for line in text.splitlines(keepends=True):
        if cur and len(cur) + len(line) > size:
            parts.append(cur)
            cur = ""
        cur += line
    if cur:
        parts.append(cur)
    return parts


def main(game: str) -> None:
    root = pathlib.Path(__file__).resolve().parent.parent / game
    out = root / "build"
    out.mkdir(exist_ok=True)
    n = 0
    for fname, cls, name, parent in GAMES[game]:
        src = (root / "src" / fname).read_text(encoding="utf-8")
        for i, part in enumerate(split_lines(src, CHUNK)):
            n += 1
            if i == 0:
                cmd = (f'local p=game.{parent} local o=p:FindFirstChild("{name}") if o then o:Destroy() end '
                       f'local s=Instance.new("{cls}") s.Name="{name}" s.Source={lua_string(part)} '
                       f's.Parent=p print("OK {name}", #s.Source)')
            else:
                cmd = (f'local s=game.{parent}.{name} s.Source=s.Source..{lua_string(part)} '
                       f'print("APPEND {name}", #s.Source)')
            path = out / f"cmd_{n:02d}_{name}.txt"
            path.write_text(cmd, encoding="utf-8")
            print(path.name, len(cmd))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "jogo-dos-ovos")
