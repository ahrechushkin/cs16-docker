#!/usr/bin/env bash
set -e

# Optional: load overrides from file (e.g. mounted volume)
CONFIG_FILE="${CONFIG_FILE:-/opt/hlds/startup.cfg}"
if [ -r "${CONFIG_FILE}" ]; then
  set +e
  # shellcheck source=/dev/null
  source "${CONFIG_FILE}"
  set -e
fi

GAME="${GAME:-cstrike}"
MAXPLAYERS="${MAXPLAYERS:-20}"
START_MAP="${START_MAP:-de_dust2}"
SERVER_NAME="${SERVER_NAME:-CS 1.6 Dedicated Server}"
INSECURE="${INSECURE:-}"
NOMASTERS="${NOMASTERS:-}"
SV_LAN="${SV_LAN:-0}"

OPTIONS=(
  -game "${GAME}"
  +maxplayers "${MAXPLAYERS}"
  +map "${START_MAP}"
  +hostname "${SERVER_NAME}"
  +rcon_password "${RCON_PASSWORD:-changeme}"
  +sv_lan "${SV_LAN}"
  ${INSECURE}
  ${NOMASTERS}
)

exec /opt/hlds/hlds_run "${OPTIONS[@]}" "$@"
