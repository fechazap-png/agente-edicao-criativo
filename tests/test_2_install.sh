#!/usr/bin/env bash
# Teste 2: install.sh duas vezes dá o mesmo resultado; skill instalada alterada gera .bak.
# Usa um repositório falso em pasta temporária (não depende de skills/ já existir).
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

F="$T/repo falso"; D="$T/destino skills"
mkdir -p "$F/skills/demo/references" "$F/skills/agente-edicao-criativo"
cp "$REPO/install.sh" "$F/"
printf -- '---\nname: demo\ndescription: teste\n---\n' > "$F/skills/demo/SKILL.md"
echo "ref" > "$F/skills/demo/references/a.md"
printf -- '---\nname: agente-edicao-criativo\ndescription: teste\n---\n' > "$F/skills/agente-edicao-criativo/SKILL.md"

impressao() { (cd "$D" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done); }

AEC_SKILLS_DIR="$D" bash "$F/install.sh" >/dev/null || falha "1ª instalação falhou"
A="$(impressao)"
AEC_SKILLS_DIR="$D" bash "$F/install.sh" >/dev/null || falha "2ª instalação falhou"
B="$(impressao)"
[ "$A" = "$B" ] || falha "resultado diferente entre as duas execuções"
ls -d "$D"/*.bak.* >/dev/null 2>&1 && falha ".bak criado sem alteração"
[ "$(cat "$D/agente-edicao-criativo/AEC_HOME")" = "$F" ] || falha "AEC_HOME errado"

echo "mexi" >> "$D/demo/SKILL.md"
AEC_SKILLS_DIR="$D" bash "$F/install.sh" >/dev/null || falha "3ª instalação falhou"
ls -d "$D"/demo.bak.* >/dev/null 2>&1 || falha "não criou demo.bak.*"
grep -q mexi "$D"/demo.bak.*/SKILL.md || falha ".bak não guardou a versão alterada"
diff -rq "$F/skills/demo" "$D/demo" >/dev/null || falha "destino não voltou a ser igual à origem"
echo "ok"
