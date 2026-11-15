# Single-stage: Node 22 + ffmpeg (audio conversion in download-file). sharp ships prebuilt binaries.
FROM node:22-bookworm-slim

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC
ENV NODE_ENV=production

RUN apt-get update && apt-get install -y --no-install-recommends \
  ca-certificates \
  ffmpeg \
  && rm -rf /var/lib/apt/lists/*

RUN corepack enable && corepack prepare pnpm@10.32.1 --activate

WORKDIR /home/app/1chat

COPY package.json pnpm-lock.yaml tsconfig.json ./
RUN mkdir -p dist data && pnpm install --frozen-lockfile

COPY src ./src
COPY default-config ./default-config

# Compile once at image build. Restarts must not re-run tsc (see docker_start.sh).
RUN pnpm run tsc

# Run node directly (exec form) so it is PID 1 and receives SIGTERM from
# `docker/podman stop`. Do not use `pnpm start` as PID 1 (signals are not
# forwarded). Dev override that remounts src: `pnpm run tsc && exec node ...`
# once — never on a production restart loop.
CMD ["node", "./dist/bridge.js"]
