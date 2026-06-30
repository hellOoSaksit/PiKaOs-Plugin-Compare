#!/usr/bin/env bash
# ===========================================================
#  Website Compare (plugin) launcher — Linux counterpart of
#  start-compare.bat. Two services only (stateless backend + Vite
#  frontend), no db/redis/minio, no login.
#    1) make sure the Docker engine answers `docker info`
#         (if not, try `sudo systemctl start docker`)
#    2) docker compose up -d --build  (backend + frontend)
#    3) open the browser (xdg-open) and exit
#  Ports: 5174 (frontend) / 8001 (backend) — see PiKaOs-Docs ports.md.
#  Logs:  docker compose logs -f backend   (or frontend)
# ===========================================================
set -uo pipefail

APP="Website Compare v0.1 (plugin)"
URL="http://localhost:5174"
HEALTH="http://127.0.0.1:8001/api/health"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

cyan()  { printf '\033[36m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
yellow(){ printf '\033[33m%s\033[0m\n' "$*"; }
red()   { printf '\033[31m%s\033[0m\n' "$*"; }

wait_docker(){ local max="$1" t=0; while ! docker info >/dev/null 2>&1; do (( t+=2 )); (( t>=max )) && return 1; printf '.'; sleep 2; done; }
wait_backend(){ local max="$1" t=0; while ! curl -fsS -m 2 -o /dev/null "$HEALTH" 2>/dev/null; do (( t+=2 )); (( t>=max )) && return 1; printf '.'; sleep 2; done; }

cyan "===== $APP ====="
echo

echo "[1/3] Checking Docker engine..."
if docker info >/dev/null 2>&1; then
  echo "      Docker is already running."
else
  if ! id -nG "$USER" | tr ' ' '\n' | grep -qx docker && ! [ -w /var/run/docker.sock ]; then
    red "      Cannot reach the Docker daemon and you're not in the 'docker' group."
    yellow "      Run the main PiKaOs ./setup.sh once (adds you to docker group + starts the daemon),"
    yellow "      then re-login (or 'newgrp docker') and re-run this script."
    exit 1
  fi
  echo "      Docker not responding — trying 'sudo systemctl start docker'..."
  sudo systemctl start docker || true
  printf '      Waiting for the engine'
  wait_docker 60 && echo || { echo; red "  *** Docker engine did not come up. ***"; exit 1; }
fi
echo

echo "[2/3] Starting the stack (backend + frontend)..."
docker compose up -d --build || { red "      ERROR: stack failed to start."; exit 1; }
printf "      Waiting for the backend API"
wait_backend 60 && { echo; echo "      Backend API is ready."; } || { echo; yellow "      Backend not ready yet — opening anyway; reload in a moment."; }
echo

echo "[3/3] Opening $URL ..."
if command -v xdg-open >/dev/null 2>&1; then xdg-open "$URL" >/dev/null 2>&1 &
else yellow "      (no xdg-open) open this manually: $URL"; fi
echo
green "      Running in Docker. Stop with ./stop-compare.sh. Logs: docker compose logs -f backend"
