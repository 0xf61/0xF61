#!/bin/bash
set -e

groupadd -g 111 docker 2>/dev/null || true
usermod -aG docker paseo 2>/dev/null || true

# Ensure agent CLI symlinks in /usr/local/bin
[ -f /home/paseo/.local/bin/agy ] && ln -sf /home/paseo/.local/bin/agy /usr/local/bin/agy
[ -f /home/paseo/.local/bin/omp ] && ln -sf /home/paseo/.local/bin/omp /usr/local/bin/omp
[ -f /home/paseo/.opencode/bin/opencode ] && ln -sf /home/paseo/.opencode/bin/opencode /usr/local/bin/opencode

if ! command -v pi >/dev/null 2>&1; then
  npm install -g --ignore-scripts @earendil-works/pi-coding-agent 2>/dev/null || true
fi

export PATH="/home/paseo/.local/bin:/home/paseo/.opencode/bin:$PATH"

exec /usr/bin/tini -- /usr/local/bin/paseo-docker-entrypoint "$@"
