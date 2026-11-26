#!/usr/bin/env bash
# Teste 10: o gancho não faz nada fora da nuvem, instala dentro dela e nunca derruba a sessão.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }
printf 'x|%s/nao-existe|%040d|.|essencial\n' "$T" 0 > "$T/lista.txt"
roda() { AEC_TERCEIROS="$T/lista.txt" AEC_SKILLS_DIR="$T/dest" AEC_CACHE="$T/cache" bash "$REPO/scripts/nuvem-inicio.sh" 2>&1; }

s="$(CLAUDE_CODE_REMOTE= roda)" || falha "fora da nuvem saiu com erro"
[ -z "$s" ] && [ ! -d "$T/dest" ] || falha "fora da nuvem deveria não fazer nada"
s="$(CLAUDE_CODE_REMOTE=true roda)" || falha "na nuvem não pode derrubar a sessão"
echo "$s" | grep -q FALHA || falha "na nuvem deveria relatar a falha de instalação"
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert "nuvem-inicio.sh" in d["hooks"]["SessionStart"][0]["hooks"][0]["command"]' "$REPO/.claude/settings.json" || falha "settings.json sem o gancho"
bash -n "$REPO/scripts/nuvem-setup.sh" || falha "nuvem-setup.sh com erro de sintaxe"
echo "ok"
