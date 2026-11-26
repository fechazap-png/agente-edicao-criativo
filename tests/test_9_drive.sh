#!/usr/bin/env bash
# Teste 9: extrai o identificador dos formatos de link do Drive e recusa link inválido.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
S="$REPO/scripts/baixar-drive.sh"
falha() { echo "FALHA: $*"; exit 1; }
confere() { r="$(bash "$S" --id "$1")"; [ "$r" = "$2" ] || falha "$1 -> '$r' (esperado $2)"; }

confere "https://drive.google.com/file/d/1AbC_d-9xyz/view?usp=sharing" "1AbC_d-9xyz"
confere "https://drive.google.com/open?id=ZZ12_ab-3" "ZZ12_ab-3"
confere "https://drive.google.com/uc?export=download&id=QQ77" "QQ77"
bash "$S" --id "https://example.com/video.mp4" >/dev/null 2>&1 && falha "aceitou link que não é do Drive"
echo "ok"
