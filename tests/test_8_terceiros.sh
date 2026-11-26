#!/usr/bin/env bash
# Teste 8: instalar-terceiros.sh instala o commit fixado, não repete e acusa commit errado.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }
g() { git -C "$T/origem" -c user.name=t -c user.email=t@example.com "$@"; }

mkdir -p "$T/origem/skills/demo"
git init -q "$T/origem" || falha "git init"
printf -- '---\nname: demo\ndescription: v1\n---\n' > "$T/origem/skills/demo/SKILL.md"
g add . && g commit -qm v1 || falha "commit v1"
V1="$(g rev-parse HEAD)"
printf -- '---\nname: demo\ndescription: v2\n---\n' > "$T/origem/skills/demo/SKILL.md"
g commit -qam v2 || falha "commit v2"
printf '# comentário\ndemo|%s|%s|skills/demo|essencial\n' "$T/origem" "$V1" > "$T/lista.txt"

roda() { AEC_TERCEIROS="$1" AEC_SKILLS_DIR="$T/dest" AEC_CACHE="$T/cache" bash "$REPO/scripts/instalar-terceiros.sh" 2>&1; }

roda "$T/lista.txt" >/dev/null || falha "1ª instalação falhou"
grep -q 'description: v1' "$T/dest/demo/SKILL.md" || falha "não instalou o commit fixado"
roda "$T/lista.txt" | grep -q 'já existe' || falha "2ª execução deveria pular"

printf 'outra|%s|%040d|skills/demo|util\n' "$T/origem" 0 > "$T/ruim.txt"
roda "$T/ruim.txt" >/dev/null && falha "commit inexistente deveria sair com erro"
[ -f "$T/dest/outra/SKILL.md" ] && falha "instalou apesar do commit errado"

n="$(grep -cvE '^[[:space:]]*(#|$)' "$REPO/scripts/terceiros.txt")"
[ "$n" -eq 13 ] || falha "terceiros.txt tem $n linhas, esperado 13"
awk -F'|' '!/^[[:space:]]*(#|$)/ && (NF!=5 || length($3)!=40)' "$REPO/scripts/terceiros.txt" | grep -q . && falha "linha mal formada"
echo "ok"
