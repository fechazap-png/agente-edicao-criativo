#!/usr/bin/env bash
# Cria um projeto de reel a partir de templates/reel.
# uso: novo-reel.sh NN slug      (ex.: novo-reel.sh 43 preco-primeiro)
# Destino: ${AEC_PROJETOS:-.}/reel-NN-slug. Recusa sobrescrever (saída 2).
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
REPO="$(dirname "$AQUI")"
MODELO="$REPO/templates/reel"

NN="${1:-}"; SLUG="${2:-}"
if [ -z "$NN" ] || [ -z "$SLUG" ]; then
  echo "uso: $0 NN slug   (ex.: $0 43 preco-primeiro)" >&2; exit 1
fi
case "$NN" in *[!0-9]*) echo "ERRO: NN precisa ser só números (recebi '$NN')." >&2; exit 1;; esac
case "$SLUG" in *[!a-z0-9-]*) echo "ERRO: slug só com letras minúsculas, números e hífen (recebi '$SLUG')." >&2; exit 1;; esac
[ -d "$MODELO" ] || { echo "ERRO: modelo não encontrado em $MODELO." >&2; exit 1; }

DESTINO="${AEC_PROJETOS:-.}/reel-$NN-$SLUG"
if [ -e "$DESTINO" ]; then
  echo "ERRO: a pasta $DESTINO já existe. Não vou sobrescrever." >&2; exit 2
fi

mkdir -p "$(dirname "$DESTINO")"
cp -R "$MODELO" "$DESTINO" || { echo "ERRO: falha ao copiar o modelo." >&2; exit 1; }
cp "$AQUI/trava-render.sh" "$AQUI/vigia-render.sh" "$AQUI/maquina.conf" "$DESTINO/"
chmod +x "$DESTINO/trava-render.sh" "$DESTINO/vigia-render.sh"

DATA="$(date +%Y-%m-%d)"
# Troca os marcadores nos .md (sed para arquivo temporário: funciona no BSD e no GNU).
find "$DESTINO" -type f -name '*.md' | while IFS= read -r f; do
  sed -e "s/{{NN}}/$NN/g" -e "s/{{SLUG}}/$SLUG/g" -e "s/{{DATA}}/$DATA/g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done

echo "Projeto criado em $DESTINO"
