#!/usr/bin/env bash
# Instala as skills deste repositório em ${AEC_SKILLS_DIR:-~/.claude/skills} (Mac/Linux).
# Idempotente: skill igual fica como está; skill instalada que foi alterada vai para
# <nome>.bak.<data-hora> antes da cópia nova. Grava o caminho do repositório em
# <destino>/agente-edicao-criativo/AEC_HOME.
set -u

REPO="$(cd "$(dirname "$0")" && pwd)"
DEST="${AEC_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$DEST" || { echo "ERRO: não consegui criar $DEST" >&2; exit 1; }

QUANDO="$(date +%Y%m%d-%H%M%S)"
N=0
for origem in "$REPO"/skills/*/; do
  [ -d "$origem" ] || continue
  nome="$(basename "$origem")"
  alvo="$DEST/$nome"
  if [ -d "$alvo" ]; then
    if diff -rq -x AEC_HOME "$origem" "$alvo" >/dev/null 2>&1; then
      echo "igual      $nome"; N=$((N + 1)); continue
    fi
    mv "$alvo" "$alvo.bak.$QUANDO" || { echo "ERRO: não consegui guardar $alvo" >&2; exit 1; }
    echo "backup     $nome -> $nome.bak.$QUANDO"
  fi
  cp -R "${origem%/}" "$alvo" || { echo "ERRO: falha ao copiar $nome" >&2; exit 1; }
  echo "instalada  $nome"
  N=$((N + 1))
done

if [ "$N" -eq 0 ]; then echo "AVISO: nenhuma skill em $REPO/skills." >&2; fi

mkdir -p "$DEST/agente-edicao-criativo"
printf '%s\n' "$REPO" > "$DEST/agente-edicao-criativo/AEC_HOME"
echo "AEC_HOME = $REPO"
echo "Pronto: $N skill(s) em $DEST. Rode scripts/doctor.sh para conferir as dependências."
