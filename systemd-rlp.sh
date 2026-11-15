[Unit]
Description=Lojban Chat Bridge
After=network-online.target docker.service
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/home/gleki/Lojban-1Chat-Bridge
# Image build is a deploy step, not a restart step:
#   ./docker_build.sh
# Restart only re-runs the container from the existing image.
ExecStart=/home/gleki/Lojban-1Chat-Bridge/docker_start.sh 9091
ExecStop=/usr/bin/docker kill 1chat
TimeoutStartSec=2min

[Install]
WantedBy=default.target
