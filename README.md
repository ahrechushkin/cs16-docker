# CS 1.6 Dedicated Server (Docker)

Counter-Strike 1.6 Dedicated Server (HLDS) built from source via SteamCMD. Runs with docker-compose.

## Requirements

- Docker and Docker Compose
- Internet (SteamCMD downloads HLDS on first build)
- amd64 host (Apple Silicon not supported)

## Quick Start

```bash
# Build (first run: ~5–15 min for HLDS download)
docker compose build

# Start
docker compose up -d

# Logs
docker compose logs -f cs16
```

Connect in-game: `connect <host>:27015` (console, e.g. `~` to open)

## How It Works

| File | Purpose |
|------|---------|
| `Dockerfile` | Debian base → SteamCMD → downloads HLDS (app 90) → copies configs |
| `steamcmd_hlds.txt` | SteamCMD script: `app_set_config 90 mod cstrike` + `app_update 90 validate` |
| `hlds_run.sh` | Entrypoint: passes env vars to `hlds_run` (map, maxplayers, hostname, etc.) |
| `assets/` | Default `server.cfg`, `mapcycle.txt`, `steam_appid.txt` |

## docker-compose.yml

```yaml
services:
  cs16:
    build: .
    image: cs16-docker:latest
    container_name: cs16
    restart: unless-stopped
    ports:
      - "26900:26900/udp"   # VAC
      - "27015:27015/udp"   # Game
      - "27015:27015/tcp"   # RCON
      - "27020:27020/udp"   # HLTV
    environment:
      SERVER_NAME: "CS 1.6 Dedicated"
      MAXPLAYERS: "20"
      START_MAP: "de_dust2"
      RCON_PASSWORD: "changeme"
      SV_LAN: "1"
      NOMASTERS: "-nomasters"
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SERVER_NAME` | CS 1.6 Dedicated Server | Server name in browser |
| `MAXPLAYERS` | 20 | Max players |
| `START_MAP` | de_dust2 | Starting map |
| `RCON_PASSWORD` | changeme | RCON password |
| `SV_LAN` | 1 | 1 = LAN mode (no Steam required), 0 = internet |
| `NOMASTERS` | -nomasters | Skips Steam master servers |

Example override:

```yaml
environment:
  SERVER_NAME: "My Server"
  MAXPLAYERS: "24"
  START_MAP: "de_inferno"
  RCON_PASSWORD: "secret123"
  SV_LAN: "0"
  NOMASTERS: ""
```

## Ports

| Port | Protocol | Use |
|------|----------|-----|
| 27015 | UDP | Game (required) |
| 27015 | TCP | RCON |
| 26900 | UDP | VAC |
| 27020 | UDP | HLTV |

For remote access, open 27015/UDP (and 27015/TCP if using RCON) in your host firewall or cloud security group.

## RCON

In-game console:

```
rcon_password yourpassword
rcon status
```

Or use [HLSW](https://www.hlsw.net/) with host, port 27015 (TCP), and the RCON password.

## Custom Configs

Mount your configs:

```yaml
volumes:
  - ./cstrike/cfg/server.cfg:/opt/hlds/cstrike/cfg/server.cfg
  - ./cstrike/cfg/mapcycle.txt:/opt/hlds/cstrike/cfg/mapcycle.txt
  - ./cstrike/maps:/opt/hlds/cstrike/maps
  - ./cstrike/addons:/opt/hlds/cstrike/addons
```

Get defaults from the container:

```bash
mkdir -p cstrike/cfg
docker compose run --rm cs16 cat /opt/hlds/cstrike/cfg/server.cfg > cstrike/cfg/server.cfg
docker compose run --rm cs16 cat /opt/hlds/cstrike/cfg/mapcycle.txt > cstrike/cfg/mapcycle.txt
```

## Commands

```bash
docker compose up -d      # Start
docker compose down       # Stop
docker compose logs -f cs16
docker compose restart cs16
```
