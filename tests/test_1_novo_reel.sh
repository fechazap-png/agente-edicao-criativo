#!/usr/bin/env bash
# Teste 1: novo-reel.sh cria a árvore esperada e recusa sobrescrever.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
[ -d "$REPO/templates/reel" ] || { echo "PULADO: templates/reel ainda não existe"; exit 77; }

T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

AEC_PROJETOS="$T" bash "$REPO/scripts/novo-reel.sh" 99 teste || falha "novo-reel.sh saiu com erro"
P="$T/reel-99-teste"
[ -d "$P" ] || falha "pasta $P não foi criada"

# todo arquivo do modelo existe na cópia
(cd "$REPO/templates/reel" && find . -type f) | while IFS= read -r f; do
  [ -f "$P/$f" ] || { echo "FALHA: falta $f"; exit 1; }
done || exit 1
for f in trava-render.sh vigia-render.sh maquina.conf; do [ -f "$P/$f" ] || falha "falta $f"; done
[ -x "$P/trava-render.sh" ] || falha "trava-render.sh sem permissão de execução"
if grep -rl '{{' "$P" --include='*.md' >/dev/null; then falha "sobrou marcador {{...}} em .md"; fi
grep -rq 'teste' "$P" --include='*.md' || falha "slug não foi substituído"

AEC_PROJETOS="$T" bash "$REPO/scripts/novo-reel.sh" 99 teste >/dev/null 2>&1
rc=$?
[ "$rc" -eq 2 ] || falha "segunda criação deveria sair com 2, saiu com $rc"
echo "ok"
