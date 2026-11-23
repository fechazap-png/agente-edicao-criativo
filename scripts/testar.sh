#!/usr/bin/env bash
# Roda todos os testes de tests/ e imprime PASSOU / FALHOU / PULADO por teste.
# Convenção: saída 0 = passou, 77 = pulado, outra = falhou. Sai com 1 se algum falhar.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
REPO="$(dirname "$AQUI")"
export AEC_REPO="$REPO"
FALHAS=0
LOGS="$(mktemp -d)"

for t in "$REPO"/tests/test_*; do
  [ -f "$t" ] || continue
  nome="$(basename "$t")"
  case "$t" in
    *.sh) bash "$t" > "$LOGS/$nome.log" 2>&1 ;;
    *.py) python3 "$t" > "$LOGS/$nome.log" 2>&1 ;;
    *) continue ;;
  esac
  rc=$?
  if [ "$rc" -eq 0 ]; then printf 'PASSOU  %s\n' "$nome"
  elif [ "$rc" -eq 77 ]; then printf 'PULADO  %s  (%s)\n' "$nome" "$(tail -1 "$LOGS/$nome.log")"
  else
    printf 'FALHOU  %s\n' "$nome"; sed 's/^/        /' "$LOGS/$nome.log" | tail -15
    FALHAS=$((FALHAS + 1))
  fi
done
rm -rf "$LOGS"

if [ "$FALHAS" -ne 0 ]; then echo "$FALHAS teste(s) falharam."; exit 1; fi
echo "Todos os testes passaram (ou foram pulados)."
