#!/usr/bin/env bash
# Teste 3: scripts de QA aprovam o vídeo bom e reprovam o ruim
# (freeze/black, loudness, zona segura e pacote). Tudo gerado com ffmpeg lavfi em pasta temporária.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
QA="$REPO/scripts/qa"
command -v ffmpeg >/dev/null || { echo "PULADO: ffmpeg não instalado"; exit 77; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }
mkdir -p "$T/bom/final" "$T/ruim/final"
FF="ffmpeg -v error -y"

# bom: testsrc + tom de 440 Hz perto de -14,5 LUFS; ruim: preto 2 s + áudio estourado a 44,1 kHz
$FF -f lavfi -i testsrc=size=1080x1920:rate=30:duration=2 \
    -f lavfi -i "aevalsrc=0.2*sin(2*PI*440*t)|0.2*sin(2*PI*440*t):s=48000:d=2" \
    -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -ar 48000 -shortest "$T/bom/final/reel_1080x1920.mp4" || falha "ffmpeg bom"
cp "$T/bom/final/reel_1080x1920.mp4" "$T/bom/final/reel_whatsapp.mp4"
$FF -f lavfi -i color=black:size=1080x1920:rate=30:duration=2 \
    -f lavfi -i "aevalsrc=0.99*sin(2*PI*440*t)|0.99*sin(2*PI*440*t):s=44100:d=2" \
    -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -ar 44100 -shortest "$T/ruim/final/reel_1080x1920.mp4" || falha "ffmpeg ruim"

# quadros para zona segura: "texto" (caixa branca) no meio vs. no topo
$FF -f lavfi -i color=black:size=1080x1920 -frames:v 1 -vf "drawbox=x=100:y=800:w=700:h=200:color=white:t=fill" "$T/bom.png" || falha "png bom"
$FF -f lavfi -i color=black:size=1080x1920 -frames:v 1 -vf "drawbox=x=100:y=60:w=700:h=200:color=white:t=fill" "$T/ruim.png" || falha "png ruim"

espera() { # espera <código> <descrição> comando...
  quer="$1"; desc="$2"; shift 2
  "$@" > "$T/saida.txt" 2>&1; rc=$?
  [ "$rc" -eq "$quer" ] || { cat "$T/saida.txt"; falha "$desc: esperava saída $quer, veio $rc"; }
}
espera 0 "freeze/black bom" python3 "$QA/verifica_freeze_black.py" "$T/bom/final/reel_1080x1920.mp4"
espera 1 "freeze/black ruim" python3 "$QA/verifica_freeze_black.py" "$T/ruim/final/reel_1080x1920.mp4"
espera 0 "loudness bom" python3 "$QA/verifica_loudness.py" "$T/bom/final/reel_1080x1920.mp4"
espera 1 "loudness ruim" python3 "$QA/verifica_loudness.py" "$T/ruim/final/reel_1080x1920.mp4"
espera 0 "zona segura bom" python3 "$QA/verifica_zona_segura.py" "$T/bom.png"
espera 1 "zona segura ruim" python3 "$QA/verifica_zona_segura.py" "$T/ruim.png"
espera 0 "pacote bom" python3 "$QA/verifica_pacote.py" "$T/bom"
espera 1 "pacote ruim" python3 "$QA/verifica_pacote.py" "$T/ruim"
echo "ok"
