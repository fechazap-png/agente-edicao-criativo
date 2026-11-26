#!/usr/bin/env bash
# Baixa um arquivo do Drive compartilhado como "qualquer pessoa com o link".
# uso: baixar-drive.sh <link> <saida>   |   baixar-drive.sh --id <link>
# Só gravação do dono ou material já borrado. Desligue o compartilhamento depois.
set -u

extrai_id() {
  case "$1" in https://drive.google.com/*|https://drive.usercontent.google.com/*) ;; *) return 1 ;; esac
  printf '%s\n' "$1" | sed -nE -e 's#.*/file/d/([A-Za-z0-9_-]+).*#\1#p' -e 't' -e 's#.*[?&]id=([A-Za-z0-9_-]+).*#\1#p'
}

SO_ID=0; [ "${1:-}" = "--id" ] && { SO_ID=1; shift; }
ID="$(extrai_id "${1:-}")" && [ -n "$ID" ] || { echo "ERRO: não é um link de arquivo do Drive." >&2; exit 2; }
[ "$SO_ID" -eq 1 ] && { echo "$ID"; exit 0; }
SAIDA="${2:?uso: baixar-drive.sh <link> <saida>}"

curl -fL --retry 3 -o "$SAIDA" "https://drive.usercontent.google.com/download?id=$ID&export=download&confirm=t" \
  || { echo "ERRO: download falhou (domínio liberado no ambiente?)." >&2; exit 1; }
if head -c 300 "$SAIDA" | grep -qiE '<!doctype html|<html'; then
  echo "ERRO: veio uma página, não o arquivo. Compartilhe como 'qualquer pessoa com o link'." >&2
  exit 1
fi
ls -l "$SAIDA"
