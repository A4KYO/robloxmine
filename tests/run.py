#!/usr/bin/env python3
"""Assemble les modules purs (avec de faux services Roblox) et lance les tests avec luau."""
import os, re, subprocess, sys, tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src")
LOGIC = ROOT + "/ServerScriptService/Game/Logic/"
HERE = os.path.dirname(os.path.abspath(__file__))

def wrap(name, path):
    source = open(path, encoding="utf-8").read().replace("--!strict", "")
    source = re.sub(r"^export type", "type", source, flags=re.M)
    return f"local {name} = (function()\n{source}\nend)()\n"

bundle = [
    "local Color3 = { fromRGB = function(r, g, b) return { r, g, b } end }\n",
    wrap("Economy", ROOT + "/ReplicatedStorage/Config/Economy.luau"),
    wrap("Abyss", ROOT + "/ReplicatedStorage/Config/Abyss.luau"),
    "local require = function(m) return m end\n",
    "local game = { GetService = function() return { Config = { Economy = Economy, Abyss = Abyss } } end }\n",
]
for name in ["Layout", "SaveData", "Daily", "MiningRules", "EconomyRules", "AbyssRules"]:
    bundle.append(wrap(name, LOGIC + name + ".luau"))
bundle.append(wrap("Poses", ROOT + "/StarterPlayerScripts/AbyssModules/Poses.luau"))
bundle.append(open(HERE + "/poses.luau", encoding="utf-8").read())
bundle.append(open(HERE + "/tests.luau", encoding="utf-8").read())

with tempfile.TemporaryDirectory() as tmp:
    path = os.path.join(tmp, "bundle.luau")
    open(path, "w", encoding="utf-8").write("".join(bundle))
    sys.exit(subprocess.call([os.environ.get("LUAU", "luau"), path]))
