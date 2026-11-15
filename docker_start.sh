#!/usr/bin/env bash
# Run the pre-built image. Compile happens in the image (see Dockerfile), not here.
#
# Production (default): only persist data/; use baked dist/ from the image.
# Dev hot-reload: DEV=1 ./docker_start.sh  — bind-mounts src/dist and recompiles once.
#
# Usage:
#   ./docker_build.sh && ./docker_start.sh [http_port]
#   DEV=1 ./docker_start.sh 9091
set -euo pipefail

cd "$(dirname "$0")"

HTTP_PORT="${1:-9091}"
NAME="${CONTAINER_NAME:-1chat}"
IMAGE="${IMAGE_NAME:-1chat}"

docker kill "$NAME" 2>/dev/null || true
docker rm "$NAME" 2>/dev/null || true

mkdir -p data

common_args=(
  --init
  --name "$NAME"
  --memory 1g
  --cpus 1
  --network=host
  --restart unless-stopped
  --log-opt max-size=1m
  --log-opt max-file=3
  -e NODE_ENV=production
  -v "$(pwd)/data:/home/app/1chat/data/:Z"
)

if [[ "${DEV:-}" == "1" ]]; then
  # Live-edit workflow: host owns src/dist; compile once then exec node (PID 1 gets SIGTERM).
  mkdir -p dist
  docker run -d "${common_args[@]}" \
    -v "$(pwd)/src:/home/app/1chat/src/:Z" \
    -v "$(pwd)/dist:/home/app/1chat/dist/:Z" \
    -v "$(pwd)/default-config:/home/app/1chat/default-config/:Z" \
    -e HTTP_PORT="$HTTP_PORT" \
    "$IMAGE" \
    bash -c "pnpm run tsc && exec node ./dist/bridge.js"
  echo "Started $NAME in DEV mode (tsc once, then node) on port $HTTP_PORT"
else
  # Production: image already contains dist/; do not remount src or recompile.
  docker run -d "${common_args[@]}" \
    -e HTTP_PORT="$HTTP_PORT" \
    "$IMAGE"
  echo "Started $NAME from image $IMAGE (no rebuild, no tsc)"
fi
