# CS 1.6 Dedicated Server (Docker)

A from-scratch build of Counter-Strike 1.6 Dedicated Server (HLDS) in Docker, runnable via docker-compose.

## Requirements

- Docker and Docker Compose
- Internet access (files are downloaded via SteamCMD during first build)
- **amd64 only** — Apple Silicon (M1/M2/M3) is not supported

## Quick Start

```bash
docker compose build
docker compose up -d
docker compose logs -f cs16
```

---

The server will be available at `<host IP>:27015` (UDP).

## Environment Variables

| Variable        | Default             | Description                  |
|-----------------|---------------------|------------------------------|
| `SERVER_NAME`   | CS 1.6 Dedicated    | Server name in the browser   |
| `MAXPLAYERS`    | 20                  | Maximum players              |
| `START_MAP`     | de_dust2            | Starting map                 |
| `RCON_PASSWORD` | changeme            | RCON password                |

Example in `docker-compose.yml`:

```yaml
environment:
  SERVER_NAME: "My CS 1.6 Server"
  MAXPLAYERS: "24"
  START_MAP: "de_inferno"
  RCON_PASSWORD: "mysecretrcon"
```

## Custom Configs and Maps

Create directories on the host and mount them:

```yaml
volumes:
  - ./cstrike/cfg/server.cfg:/opt/hlds/cstrike/cfg/server.cfg
  - ./cstrike/cfg/mapcycle.txt:/opt/hlds/cstrike/cfg/mapcycle.txt
  - ./cstrike/maps:/opt/hlds/cstrike/maps
  - ./cstrike/addons:/opt/hlds/cstrike/addons
```

Copy base config files from the container:

```bash
mkdir -p cstrike/cfg
docker compose run --rm cs16 cat /opt/hlds/cstrike/cfg/server.cfg > cstrike/cfg/server.cfg
docker compose run --rm cs16 cat /opt/hlds/cstrike/cfg/mapcycle.txt > cstrike/cfg/mapcycle.txt
```

After editing, uncomment the `volumes` section in `docker-compose.yml`.

## Ports

- **27015/udp** — Game (required)
- **27015/tcp** — RCON
- **27020/udp** — HLTV (optional)

## RCON

Connect using the password from `RCON_PASSWORD` (or from `server.cfg`). Client examples: [HLSW](https://www.hlsw.net/) or in-game console:

```
rcon_password yourpassword
rcon status
```

## Stop

```bash
docker compose down
```
