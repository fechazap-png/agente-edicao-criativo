#!/usr/bin/env bash
# Gancho de início de sessão. Só age na nuvem; nunca impede a sessão de abrir.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
AQUI="$(cd "$(dirname "$0")" && pwd)"
bash "$AQUI/instalar-terceiros.sh" 2>&1 | tail -20
exit 0
