#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
export NODE_ENV=development
export PORT=5000
export CLIENT_URL=http://localhost:5173
export MONGO_URI="${MONGO_URI:-mongodb://127.0.0.1:27017/eirene_lab}"
# Local sessions last until the server restarts.
export JWT_SECRET="$(node -p "require('node:crypto').randomBytes(32).toString('hex')")"
export JWT_REFRESH_SECRET="$(node -p "require('node:crypto').randomBytes(32).toString('hex')")"

npm --prefix server run build
(cd server && exec node dist/index.js) &
api_pid=$!
trap 'kill "$api_pid" 2>/dev/null || true; wait "$api_pid" 2>/dev/null || true' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
for ((attempt=0; attempt<40; attempt++)); do
    kill -0 "$api_pid" || { echo "Не удалось запустить API. Проверьте MongoDB и порт 5000." >&2; exit 1; }
    if curl -fsS --max-time 1 http://localhost:5000/api/health >/dev/null 2>&1; then
        break
    fi
    sleep 1
done
curl -fsS --max-time 2 http://localhost:5000/api/health >/dev/null
cd client
node node_modules/vite/bin/vite.js --host localhost --port 5173 --strictPort
