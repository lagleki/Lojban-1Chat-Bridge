#!/usr/bin/env bash
# Build the production image once. Restart should NOT rebuild.
# Usage:
#   ./docker_build.sh           # cached layers (default)
#   ./docker_build.sh --no-cache
set -euo pipefail

cd "$(dirname "$0")"

extra=()
if [[ "${1-}" == "--no-cache" ]]; then
  extra+=(--no-cache)
fi

# BuildKit cache makes repeated builds cheap when Dockerfile/deps are unchanged.
DOCKER_BUILDKIT=1 docker build "${extra[@]}" -t 1chat .
echo "Built image: 1chat"
