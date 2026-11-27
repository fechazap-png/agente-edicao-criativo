#!/usr/bin/env bash
# Confere o que o agente precisa na máquina. Não instala nada.
# Saída 0 se nada crítico falta (ffmpeg, node, python3); 1 caso contrário.
# Versão antiga de node/python aparece como VELHO (aviso, não crítico).
set -u

SKILLS="${AEC_SKILLS_DIR:-$HOME/.claude/skills}"
CRITICO=0

linha() { printf '%-6s  %-24s  %-22s  %s\n' "$1" "$2" "$3" "$4"; }

# versao_ok "3.9.6" 3 11  -> 0 se >= 3.11
versao_ok() {
  maj="$(echo "$1" | cut -d. -f1)"; min="$(echo "$1" | cut -d. -f2)"
  [ "${maj:-0}" -gt "$2" ] || { [ "${maj:-0}" -eq "$2" ] && [ "${min:-0}" -ge "$3" ]; }
}

printf '%-6s  %-24s  %-22s  %s\n' "ESTADO" "ITEM" "DETALHE" "PARA QUE SERVE"
echo "------  ------------------------  ----------------------  ------------------------------"

for b in ffmpeg ffprobe; do
  if command -v "$b" >/dev/null 2>&1; then
    v="$("$b" -version 2>/dev/null | head -1 | awk '{print $3}')"
    linha OK "$b" "$v" "corte, mix, render final e QA"
  else
    linha FALTA "$b" "-" "corte, mix, render final e QA"; CRITICO=1
  fi
done

if command -v node >/dev/null 2>&1; then
  v="$(node -v | tr -d v)"
  if versao_ok "$v" 20 0; then linha OK node "$v" "HyperFrames (motion e render)"
  else linha VELHO node "$v (precisa >=20)" "HyperFrames (motion e render)"; fi
else
  linha FALTA node "-" "HyperFrames (motion e render)"; CRITICO=1
fi

PY=""
for c in python3.14 python3.13 python3.12 python3.11 python3; do
  if command -v "$c" >/dev/null 2>&1; then PY="$c"; break; fi
done
if [ -n "$PY" ]; then
  v="$("$PY" -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])')"
  if versao_ok "$v" 3 11; then linha OK "$PY" "$v" "Whisper, scripts de QA"
  else linha VELHO "$PY" "$v (precisa >=3.11)" "Whisper, scripts de QA"; fi
else
  linha FALTA python3 "-" "Whisper, scripts de QA"; CRITICO=1
fi

if [ -d "/Applications/Google Chrome.app" ] || command -v google-chrome >/dev/null 2>&1 || command -v google-chrome-stable >/dev/null 2>&1; then
  linha OK "Google Chrome" "-" "captura de quadros do HyperFrames"
else
  linha FALTA "Google Chrome" "-" "captura de quadros do HyperFrames"
fi

w="$(ls -d "$HOME"/.cache/huggingface/hub/*whisper* 2>/dev/null | head -1)"
if [ -n "$w" ]; then linha OK "modelo Whisper" "$(basename "$w" | sed 's/^models--//')" "transcrição e legendas"
else linha FALTA "modelo Whisper" "~/.cache/huggingface" "transcrição e legendas"; fi

echo
echo "Skills de terceiros em $SKILLS:"
for s in hyperframes:"compor e renderizar motion" \
         hyperframes-core:"núcleo do HyperFrames" \
         hyperframes-animation:"animações" \
         hyperframes-audio:"áudio no HyperFrames" \
         hyperframes-cli:"render pela linha de comando" \
         real-sfx:"efeitos sonoros reais" \
         embedded-captions:"legendas embutidas" \
         talking-head-recut:"recorte de fala para câmera" \
         motion-graphics:"motion graphics" \
         style-sampling:"amostrar estilos de referência" \
         marketing-psychology:"gancho, CTA e objeção" \
         motionmaxxing:"motion de peça especial" \
         website-to-video:"vídeo a partir de site" \
         verification-before-completion:"evidência antes de dizer pronto (obra/superpowers)" \
         writing-skills:"criar e validar skills (obra/superpowers)" \
         brainstorming:"explorar ideia antes de criar (obra/superpowers)" \
         writing-plans:"plano de várias etapas (obra/superpowers)" \
         systematic-debugging:"achar a causa antes de corrigir (obra/superpowers)"; do
  nome="${s%%:*}"; uso="${s#*:}"
  if [ -f "$SKILLS/$nome/SKILL.md" ]; then linha OK "$nome" "-" "$uso"
  elif [ -n "$(find "$HOME/.claude/plugins" -path "*/skills/$nome/SKILL.md" 2>/dev/null | head -1)" ]; then linha OK "$nome" "plugin" "$uso"
  else linha FALTA "$nome" "-" "$uso"; fi
done

if [ -d "$SKILLS/agente-edicao-video" ]; then
  echo
  echo "AVISO: $SKILLS/agente-edicao-video existe e duplica os gatilhos do agente-edicao-criativo."
  echo "       Considere desativá-la (mover para fora de $SKILLS) depois de conferir."
fi

echo
if [ "$CRITICO" -ne 0 ]; then echo "Falta item crítico (ffmpeg, node ou python3)."; exit 1; fi
echo "Nada crítico faltando."
exit 0
