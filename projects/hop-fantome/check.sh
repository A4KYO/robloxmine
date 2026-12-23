#!/bin/bash
# Compile, vérifie les types, lance les tests et construit le fichier de jeu.
# Outils attendus dans le PATH : rojo, luau-lsp, lune. DEFS = globalTypes.d.luau de luau-lsp.
cd "$(dirname "$0")" || exit 1
rojo sourcemap default.project.json -o sourcemap.json || exit 1
luau-lsp analyze --sourcemap=sourcemap.json --definitions="$DEFS" --no-strict-dm-types src; types=$?
[ -f tests/run.luau ] && { lune run tests/run.luau; tests=$?; }
rojo build default.project.json -o hop-fantome.rbxl; build=$?
echo "types=$types tests=${tests:-absent} build=$build"
