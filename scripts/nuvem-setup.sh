#!/usr/bin/env bash
# Cole este conteúdo no campo "setup script" do ambiente em claude.ai/code.
# Precisa terminar em ~5 min para o ambiente ficar em cache. Nunca falha a sessão.
apt-get update -qq || true
apt-get install -y -qq ffmpeg || true
pip install -q numpy scipy soundfile faster-whisper \
  || pip install -q --break-system-packages numpy scipy soundfile faster-whisper || true
