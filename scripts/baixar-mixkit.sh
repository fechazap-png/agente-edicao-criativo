#!/usr/bin/env bash
# Baixa os sons do Mixkit listados em catalog/manifesto-mixkit.json para ${AEC_MIXKIT_DIR:-~/sfx-mixkit}.
# A licença do Mixkit não permite redistribuir os arquivos: cada máquina baixa o seu.
# Itens sem URL de origem no manifesto aparecem como "manual" (baixe pelo site do Mixkit).
# Pede confirmação antes de baixar. Arquivos já presentes são pulados.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
MANIFESTO="$(dirname "$AQUI")/catalog/manifesto-mixkit.json"
DEST="${AEC_MIXKIT_DIR:-$HOME/sfx-mixkit}"
[ -f "$MANIFESTO" ] || { echo "ERRO: manifesto não encontrado em $MANIFESTO." >&2; exit 1; }

# Lista "arquivo<TAB>url" (url vazia = manual). Aceita lista ou {"itens": [...]}.
LISTA="$(python3 - "$MANIFESTO" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
if isinstance(d, dict):
    d = next((v for v in d.values() if isinstance(v, list)), [])
for it in d:
    nome = it.get("arquivo") or it.get("nome") or ""
    url = it.get("url_origem") or it.get("url") or ""
    if nome:
        print("%s\t%s" % (nome, url))
PY
)" || { echo "ERRO: não consegui ler o manifesto." >&2; exit 1; }

BAIXAR="$(printf '%s\n' "$LISTA" | awk -F '\t' -v d="$DEST" '$2 != "" {print}' | while IFS="$(printf '\t')" read -r n u; do [ -f "$DEST/$n" ] || printf '%s\t%s\n' "$n" "$u"; done)"
MANUAL="$(printf '%s\n' "$LISTA" | awk -F '\t' '$2 == "" && $1 != "" {print $1}')"

if [ -n "$MANUAL" ]; then
  echo "Sem URL no manifesto (manual, baixe pelo site do Mixkit e coloque em $DEST):"
  printf '%s\n' "$MANUAL" | sed 's/^/  manual  /'
fi
if [ -z "$BAIXAR" ]; then echo "Nada para baixar automaticamente."; exit 0; fi

N="$(printf '%s\n' "$BAIXAR" | wc -l | tr -d ' ')"
printf 'Baixar %s arquivo(s) para %s? [s/N] ' "$N" "$DEST"
read -r resp
case "$resp" in s|S|sim|SIM) ;; *) echo "Cancelado."; exit 1;; esac

mkdir -p "$DEST"
FALHAS=0
TAB="$(printf '\t')"
while IFS="$TAB" read -r n u; do
  if curl -fsSL "$u" -o "$DEST/$n.parcial"; then mv "$DEST/$n.parcial" "$DEST/$n"; echo "OK    $n"
  else rm -f "$DEST/$n.parcial"; echo "ERRO  $n" >&2; FALHAS=$((FALHAS + 1)); fi
done <<EOF
$BAIXAR
EOF
[ "$FALHAS" -eq 0 ] || { echo "$FALHAS download(s) falharam." >&2; exit 1; }
