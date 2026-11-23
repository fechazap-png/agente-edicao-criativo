#!/usr/bin/env bash
# Teste 7: scan-segredos.sh bloqueia chave falsa e não acusa a palavra "desenhado".
# A chave falsa é montada em tempo de execução para não ficar escrita no repositório.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
SCAN="$REPO/scripts/scan-segredos.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

mkdir -p "$T/limpo" "$T/sujo"
printf 'O roteiro foi desenhado em 3 atos.\nResolução 1080x1920, 30 fps, -14 LUFS.\n' > "$T/limpo/notas.md"
bash "$SCAN" "$T/limpo" >/dev/null 2>&1 || { bash "$SCAN" "$T/limpo"; falha "falso positivo no texto limpo"; }

chave="sk""-$(printf 'A%.0s' $(seq 1 24))"
printf 'config: %s\n' "$chave" > "$T/sujo/config.txt"
saida="$(bash "$SCAN" "$T/sujo" 2>&1)"; rc=$?
[ "$rc" -eq 1 ] || falha "chave falsa não foi bloqueada (saída $rc)"
echo "$saida" | grep -q 'config.txt:1' || falha "não mostrou arquivo:linha"
echo "$saida" | grep -q "$chave" && falha "mostrou a chave inteira"
echo "ok"
