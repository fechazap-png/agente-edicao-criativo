#!/usr/bin/env bash
# Teste 4: a segunda tentativa de acquire falha; trava de PID morto só avisa (saída 3) e não é apagada.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
TR="$REPO/scripts/trava-render.sh"
T="$(mktemp -d)"; export AEC_LOCK_DIR="$T"
sleep 30 & VIVO=$!
trap 'kill $VIVO 2>/dev/null; rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

bash "$TR" acquire "$VIVO" >/dev/null || falha "primeiro acquire falhou"
bash "$TR" acquire "$$" >/dev/null 2>&1; rc=$?
[ "$rc" -eq 1 ] || falha "segundo acquire deveria sair com 1 (ocupada), saiu com $rc"

kill "$VIVO"; wait "$VIVO" 2>/dev/null
bash "$TR" acquire "$$" </dev/null >/dev/null 2>&1; rc=$?
[ "$rc" -eq 3 ] || falha "trava velha deveria sair com 3, saiu com $rc"
[ -d "$T/.render-lock" ] || falha "trava velha foi apagada sozinha"

bash "$TR" release --forcar >/dev/null || falha "release --forcar falhou"
[ -d "$T/.render-lock" ] && falha "release não removeu a trava"
bash "$TR" acquire "$$" >/dev/null || falha "acquire depois do release falhou"
echo "ok"
