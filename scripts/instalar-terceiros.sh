#!/usr/bin/env bash
# Instala as skills de terceiros nas versões fixadas em terceiros.txt. Nada vai para o git.
# Destino: ${AEC_SKILLS_DIR:-~/.claude/skills}. Skill que já existe não é tocada.
set -u -o pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
LISTA="${AEC_TERCEIROS:-$AQUI/terceiros.txt}"
DEST="${AEC_SKILLS_DIR:-$HOME/.claude/skills}"
CACHE="${AEC_CACHE:-$HOME/.cache/aec/terceiros}"
mkdir -p "$DEST" "$CACHE" || exit 1
FALHAS=0

instala() { # nome url commit caminho
  local alvo="$DEST/$1" clone padrao
  clone="$CACHE/$(printf '%s' "$2" | cksum | cut -d' ' -f1)"
  [ -d "$clone/.git" ] || git clone -q --filter=blob:none --no-checkout "$2" "$clone" </dev/null 2>/dev/null || return 1
  padrao="/$4/"; [ "$4" = "." ] && padrao='/*'
  git -C "$clone" sparse-checkout set --no-cone "$padrao" </dev/null 2>/dev/null || return 1
  git -C "$clone" checkout -q -f "$3" </dev/null 2>/dev/null || return 1
  [ -f "$clone/$4/SKILL.md" ] || return 1
  mkdir -p "$alvo" && (cd "$clone/$4" && tar --exclude=.git -cf - .) | (cd "$alvo" && tar -xf -)
}

while IFS='|' read -r nome url commit caminho prio; do
  case "$nome" in ''|\#*) continue ;; esac
  if [ -f "$DEST/$nome/SKILL.md" ]; then echo "já existe  $nome"; continue; fi
  if instala "$nome" "$url" "$commit" "$caminho"; then echo "instalada  $nome"
  else echo "FALHA      $nome ($prio): $url @ ${commit:0:10}"; FALHAS=$((FALHAS + 1)); fi
done < "$LISTA"

[ "$FALHAS" -eq 0 ] || { echo "$FALHAS skill(s) não instaladas."; exit 1; }
