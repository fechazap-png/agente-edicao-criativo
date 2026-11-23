#!/usr/bin/env bash
# Baixa Archivo Black (400) e Archivo SemiBold (600), licença OFL, para templates/reel/hf/fonts,
# SOMENTE se ainda não existirem. Pede confirmação antes. Não envia dado nenhum.
# Arquivos woff2 do Google Fonts servidos pelo espelho Fontsource (jsDelivr); OFL do repositório google/fonts.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
DEST="$(dirname "$AQUI")/templates/reel/hf/fonts"
mkdir -p "$DEST"

# arquivo|url
LISTA="archivo-black-latin-400-normal.woff2|https://cdn.jsdelivr.net/fontsource/fonts/archivo-black@latest/latin-400-normal.woff2
archivo-latin-600-normal.woff2|https://cdn.jsdelivr.net/fontsource/fonts/archivo@latest/latin-600-normal.woff2
OFL-ArchivoBlack.txt|https://raw.githubusercontent.com/google/fonts/main/ofl/archivoblack/OFL.txt
OFL-Archivo.txt|https://raw.githubusercontent.com/google/fonts/main/ofl/archivo/OFL.txt"

FALTAM=""
while IFS='|' read -r nome url; do
  [ -f "$DEST/$nome" ] || FALTAM="$FALTAM$nome|$url
"
done <<EOF
$LISTA
EOF

if [ -z "$FALTAM" ]; then echo "Fontes já presentes em $DEST. Nada a baixar."; exit 0; fi

echo "Vou baixar para $DEST:"
printf '%s' "$FALTAM" | while IFS='|' read -r nome url; do echo "  $nome  <-  $url"; done
printf 'Confirmar download? [s/N] '
read -r resp
case "$resp" in s|S|sim|SIM) ;; *) echo "Cancelado."; exit 1;; esac

ERRO=0
printf '%s' "$FALTAM" | while IFS='|' read -r nome url; do
  if curl -fsSL "$url" -o "$DEST/$nome.parcial"; then
    mv "$DEST/$nome.parcial" "$DEST/$nome"; echo "OK  $nome"
  else
    rm -f "$DEST/$nome.parcial"; echo "ERRO ao baixar $nome" >&2; exit 1
  fi
done || ERRO=1
exit "$ERRO"
