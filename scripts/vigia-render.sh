#!/usr/bin/env bash
# Vigia de memória do render.
#
# uso:
#   vigia-render.sh start <PID-do-render> [etapa]   confere limites e vigia em segundo plano
#   vigia-render.sh stop                            encerra o vigia
#
# Antes de começar: aborta (saída 1) com disco livre < MIN_LIVRE_GB ou swap > MAX_SWAP_GB.
# Durante: mata o PID do render se a memória livre cair abaixo de MIN_MEM_LIVRE_PCT %
# ou se o swap crescer mais que MAX_SWAP_CRESCIMENTO_GB desde o início.
# Limites em maquina.conf ao lado deste script (ou AEC_MAQUINA_CONF).
# Estado e log em AEC_LOCK_DIR (padrão ~/.cache/aec): .vigia.pid e vigia.log.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
CONF="${AEC_MAQUINA_CONF:-$AQUI/maquina.conf}"
MIN_LIVRE_GB=5; MAX_SWAP_GB=3; MIN_MEM_LIVRE_PCT=20; MAX_SWAP_CRESCIMENTO_GB=1.5; INTERVALO_S=5
# shellcheck disable=SC1090
[ -f "$CONF" ] && . "$CONF"

DIR="${AEC_LOCK_DIR:-$HOME/.cache/aec}"
PIDF="$DIR/.vigia.pid"
LOG="$DIR/vigia.log"
mkdir -p "$DIR"

agora() { date +%H:%M:%S; }

# swap usado em MB
swap_mb() {
  if [ "$(uname)" = "Darwin" ]; then
    sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9.]+)M.*/\1/'
  else
    free -m | awk '/^Swap:/ {print $3}'
  fi
}

# memória livre em % inteiro (macOS: free+inactive+speculative+purgeable sobre o total)
mem_livre_pct() {
  if [ "$(uname)" = "Darwin" ]; then
    total="$(sysctl -n hw.memsize)"
    vm_stat | awk -v total="$total" '
      /page size of/ { for (i=1;i<=NF;i++) if ($i ~ /^[0-9]+$/) ps=$i }
      /^Pages (free|inactive|speculative|purgeable):/ { gsub("\\.","",$NF); livre+=$NF }
      END { printf "%d", livre*ps*100/total }'
  else
    free -m | awk '/^Mem:/ {printf "%d", $7*100/$2}'
  fi
}

# disco livre em GB inteiro na pasta atual
disco_livre_gb() { df -Pk . | awk 'NR==2 {printf "%d", $4/1048576}'; }

maior() { awk -v a="$1" -v b="$2" 'BEGIN {exit !(a > b)}'; }

case "${1:-}" in
  start)
    alvo="${2:-}"
    etapa="${3:-render}"
    case "$alvo" in ''|*[!0-9]*) echo "uso: $0 start <PID-do-render> [etapa]" >&2; exit 2;; esac
    if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
      echo "ERRO: já existe um vigia rodando (PID $(cat "$PIDF")). Rode '$0 stop' antes." >&2; exit 1
    fi
    disco="$(disco_livre_gb)"; base="$(swap_mb)"
    if [ "$disco" -lt "${MIN_LIVRE_GB%.*}" ]; then
      echo "ERRO: só ${disco} GB livres em disco (mínimo ${MIN_LIVRE_GB} GB). Libere espaço antes do render." >&2; exit 1
    fi
    if maior "$base" "$(awk -v g="$MAX_SWAP_GB" 'BEGIN {print g*1024}')"; then
      echo "ERRO: swap já está em ${base} MB (máximo ${MAX_SWAP_GB} GB). Feche programas ou reinicie antes do render." >&2; exit 1
    fi
    limite_mb="$(awk -v g="$MAX_SWAP_CRESCIMENTO_GB" 'BEGIN {print g*1024}')"
    echo "$(agora) INÍCIO $etapa pid=$alvo swap=${base}M livre=$(mem_livre_pct)% disco=${disco}G" >> "$LOG"
    (
      while kill -0 "$alvo" 2>/dev/null; do
        s="$(swap_mb)"; f="$(mem_livre_pct)"; cresc="$(awk -v a="$s" -v b="$base" 'BEGIN {print a-b}')"
        echo "$(agora) $etapa swap=${s}M (+${cresc}) livre=${f}%" >> "$LOG"
        if [ "${f:-100}" -lt "$MIN_MEM_LIVRE_PCT" ] || maior "$cresc" "$limite_mb"; then
          echo "$(agora) PARADA $etapa: livre=${f}% swap+${cresc}M; matando PID $alvo" >> "$LOG"
          echo "VIGIA: render parado (memória livre ${f}%, swap +${cresc} MB). Veja $LOG" >&2
          kill "$alvo" 2>/dev/null
          exit 0
        fi
        sleep "$INTERVALO_S"
      done
    ) &
    echo $! > "$PIDF"
    echo "Vigia ligado (PID $!) para o render $alvo. Log: $LOG"
    ;;
  stop)
    if [ -f "$PIDF" ]; then kill "$(cat "$PIDF")" 2>/dev/null; rm -f "$PIDF"; fi
    echo "$(agora) FIM swap=$(swap_mb)M livre=$(mem_livre_pct)%" >> "$LOG"
    echo "Vigia desligado."
    ;;
  *)
    echo "uso: $0 start <PID-do-render> [etapa] | stop" >&2; exit 2
    ;;
esac
