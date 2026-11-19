#!/usr/bin/env bash
# One-shot: generate internal Wazuh secrets + hashed user db + seed agent config.
# Re-run is a no-op once data/secrets/internal.env exists.
set -euo pipefail
cd "$(dirname "$0")"

SEC=data/secrets
mkdir -p "$SEC" data/manager/api data/manager/queue data/manager/logs \
  data/manager/multigroups data/manager/shared/default data/feeds
chmod 700 data/secrets

if [ -f "$SEC/internal.env" ]; then
  echo "already bootstrapped: $SEC/internal.env"
  exit 0
fi

gen() { openssl rand -base64 48 | tr -dc 'A-Za-z0-9' | cut -c1-24; }
bcrypt() { docker run --rm --network none httpd:alpine htpasswd -nbBC 12 '' "$1" | cut -d: -f2; }

IDX=$(gen); DASH=$(gen); API=$(gen); AGENT=$(gen)

cat > "$SEC/internal.env" <<ENV
INDEXER_PASSWORD=$IDX
DASHBOARD_PASSWORD=$DASH
API_PASSWORD=$API
WAZUH_REGISTRATION_PASSWORD=$AGENT
ENV

printf '%s' "$AGENT" > "$SEC/authd.pass"

cat > "$SEC/internal_users.yml" <<USERS
---
_meta:
  type: "internalusers"
  config_version: 2

admin:
  hash: "$(bcrypt "$IDX")"
  reserved: true
  backend_roles:
  - "admin"
  description: "wazuh admin"

kibanaserver:
  hash: "$(bcrypt "$DASH")"
  reserved: true
  description: "wazuh dashboard server user"
USERS

cat > "$SEC/wazuh.yml" <<WYML
hosts:
  - 1513629884013:
      url: "https://wazuh-manager"
      port: 55000
      username: wazuh-wui
      password: "$API"
      run_as: true
WYML

cp config/agent/agent.conf data/manager/shared/default/agent.conf
chmod 600 "$SEC/internal.env"
chmod 644 "$SEC/internal_users.yml" "$SEC/wazuh.yml" "$SEC/authd.pass"

printf '\nSecrets written.\n  dashboard login : admin / %s\n  kibanaserver    : %s\n  wazuh-wui API   : %s\n  agent enroll    : %s\nStore them in Proton Pass (selfhost/wazuh) before you forget.\n' \
  "$IDX" "$DASH" "$API" "$AGENT"
