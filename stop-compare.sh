#!/usr/bin/env bash
# ===========================================================
#  Website Compare (plugin) — stop the stack (Linux).
#  Compare keeps no state, so there are no data volumes to lose;
#  `down` just removes the containers + network. The named
#  compare_node_modules volume is kept (faster next start);
#  wipe it too with:  ./stop-compare.sh --volumes   (or -v)
# ===========================================================
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; cd "$ROOT"

DOWN=(down)
case "${1:-}" in --volumes|-v) DOWN=(down -v) ;; esac

echo "Stopping Website Compare..."
docker compose "${DOWN[@]}"
printf '\033[32m%s\033[0m\n' "Stopped."
