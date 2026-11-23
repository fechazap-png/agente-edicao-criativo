#!/usr/bin/env bash
# Trava de render: um render/Whisper/mix pesado por vez na máquina inteira.
#
# uso:
#   trava-render.sh acquire [PID]   trava para PID (padrão: o processo que chamou, $PPID)
#   trava-render.sh release [--forcar]   libera (só se a trava for do chamador, ou com --forcar)
#   trava-render.sh status
#
# Padrão dentro de um script de render:
#   "$AQUI/trava-render.sh" acquire $$ || exit 1
#   trap '"$AQUI/trava-render.sh" release' EXIT
#
# Saídas: 0 ok · 1 trava ocupada por processo vivo · 2 uso errado
#         3 trava velha (PID morto): só avisa e pergunta; nunca apaga sozinha.
# A pasta da trava fica em AEC_LOCK_DIR (padrão ~/.cache/aec, comum a todos os reels).
set -u

DIR="${AEC_LOCK_DIR:-$HOME/.cache/aec}"
LOCK="$DIR/.render-lock"

pid_da_trava() { cat "$LOCK/pid" 2>/dev/null || echo ""; }
vivo() { [ -n "$1" ] && kill -0 "$1" 2>/dev/null; }

avisar_velha() {
  p="$(pid_da_trava)"
  desde="$(stat -f '%Sm' "$LOCK" 2>/dev/null || stat -c '%y' "$LOCK" 2>/dev/null || echo '?')"
  echo "AVISO: existe uma trava velha em $LOCK (PID ${p:-desconhecido} não está mais rodando; criada em $desde)." >&2
  echo "Confira se nenhum render está ativo. Para liberar, rode: $0 release --forcar" >&2
}

case "${1:-}" in
  acquire)
    meu="${2:-$PPID}"
    mkdir -p "$DIR" || { echo "ERRO: não consegui criar $DIR" >&2; exit 2; }
    if mkdir "$LOCK" 2>/dev/null; then
      echo "$meu" > "$LOCK/pid"
      echo "Trava adquirida por PID $meu ($LOCK)."
      exit 0
    fi
    p="$(pid_da_trava)"
    if vivo "$p"; then
      echo "ERRO: trava ocupada pelo PID $p. Espere o outro render terminar." >&2
      exit 1
    fi
    avisar_velha
    exit 3
    ;;
  release)
    [ -d "$LOCK" ] || exit 0
    p="$(pid_da_trava)"
    if [ "${2:-}" = "--forcar" ] || [ "$p" = "$PPID" ] || [ -z "$p" ]; then
      rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null
      echo "Trava liberada."
      exit 0
    fi
    echo "ERRO: a trava é do PID $p, não deste processo ($PPID). Use --forcar se tiver certeza." >&2
    exit 1
    ;;
  status)
    if [ ! -d "$LOCK" ]; then echo "Livre."; exit 0; fi
    p="$(pid_da_trava)"
    if vivo "$p"; then echo "Ocupada pelo PID $p."; exit 1; fi
    avisar_velha
    exit 3
    ;;
  *)
    echo "uso: $0 acquire [PID] | release [--forcar] | status" >&2
    exit 2
    ;;
esac
