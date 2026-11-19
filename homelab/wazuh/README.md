# Wazuh

Wazuh 4.14 single-node (indexer + manager + dashboard + agent) for ARM64 (Raspberry Pi 5).

## Components

| Service | Purpose | Limits |
|---|---|---|
| wazuh-indexer | OpenSearch-based indexer | 2 CPU / 2500M |
| wazuh-manager | Analysis engine, filebeat output | 2 CPU / 1500M |
| wazuh-dashboard | Web user interface | 1 CPU / 900M |
| wazuh-agent | Local host monitoring | 0.5 CPU / 300M |

## Initial Setup

1. Generate internal credentials:
   ```bash
   ./bootstrap.sh
   ```
   This generates passwords locally into `data/secrets/internal.env` (never committed).

2. Generate node SSL certificates:
   ```bash
   docker compose -f generate-certs.yml run --rm generator
   ```
   Certificates are generated into `config/wazuh_indexer_ssl_certs/` (gitignored).

3. Start the stack:
   ```bash
   docker compose up -d
   ```
