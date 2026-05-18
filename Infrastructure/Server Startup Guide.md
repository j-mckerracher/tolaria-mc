---
type: reference
_organized: true
title: Server Startup Guide
tags:
  - "#infrastructure/servers"
  - "#reference"
---

needs to be complete
# Server Startup Guide

All local servers and how to start them. A unified watchdog at `~/bin/server-watchdog.sh` runs every 5 minutes via cron and auto-restarts any of these if they go down.

---

## 1. OpenViking

**What it is:** Local vector/context database used by AI agents.  
**Port:** `1933`  
**Managed by:** macOS LaunchAgent (`com.openviking.server`)

### Start

```bash
launchctl bootstrap gui/504 ~/Library/LaunchAgents/com.openviking.server.plist
launchctl kickstart gui/504/com.openviking.server
```

### Verify it's running

```bash
lsof -nP -iTCP:1933 -sTCP:LISTEN
```

### Stop

```bash
launchctl bootout gui/504/com.openviking.server
```

### Logs

```
~/Library/Logs/OpenViking/watchdog.log
```

---

## 2. Prefect Server

**What it is:** Workflow orchestration UI and API server.  
**Port:** `4200`  
**UI:** http://127.0.0.1:4200  
**API:** http://127.0.0.1:4200/api  
**Managed by:** Python venv at `~/prefect-env/`

### Start

```bash
nohup ~/prefect-env/bin/prefect server start >> ~/Library/Logs/server-watchdog/prefect-server.log 2>&1 &
```

### Point your Prefect client at it

```bash
~/prefect-env/bin/prefect config set PREFECT_API_URL=http://127.0.0.1:4200/api
```

### Verify it's running

```bash
lsof -nP -iTCP:4200 -sTCP:LISTEN
# or open http://127.0.0.1:4200 in a browser
```

### Stop

```bash
# Find the PID and kill it
lsof -nP -iTCP:4200 -sTCP:LISTEN | awk 'NR>1 {print $2}' | xargs kill
```

### Logs

```
~/Library/Logs/server-watchdog/prefect-server.log
```

---

## 3. Opik

**What it is:** LLM observability and tracing server (runs in Docker via OrbStack).  
**Port:** `5173`  
**UI:** http://localhost:5173  
**Managed by:** Docker Compose in `~/opik/`

### Start

```bash
cd ~/opik
./opik.sh
```

> **Note:** OrbStack must be running first. If it isn't, open the OrbStack app before running this.

### Start in background (detached)

```bash
cd ~/opik
docker compose up -d
```

### Verify it's running

```bash
curl -s -o /dev/null -w "%{http_code}" http://localhost:5173/
# Should return: 200
```

### Stop

```bash
cd ~/opik
docker compose down
```

### Logs

```
~/Library/Logs/server-watchdog/opik-compose.log
```

---

## 4. Discord Trigger Listener

**What it is:** Python bot that listens for Discord messages and triggers agent workflows.  
**Managed by:** PID file at `~/Code/Mine/agent-development/logs/trigger_listener.pid`

### Start

```bash
cd ~/Code/Mine/agent-development
nohup python3 discord_trigger_listener.py \
  --repo ~/Code/mcs-products-mono-ui \
  --runner-script ~/Code/mcs-products-mono-ui/.claude/agent-runner/run_headless.py \
  >> logs/trigger_listener_stdout.log 2>&1 &
echo $! > logs/trigger_listener.pid
```

### Verify it's running

```bash
pid=$(cat ~/Code/Mine/agent-development/logs/trigger_listener.pid)
kill -0 "$pid" && echo "Running (PID $pid)" || echo "Not running"
```

### Stop

```bash
pid=$(cat ~/Code/Mine/agent-development/logs/trigger_listener.pid)
kill "$pid"
rm ~/Code/Mine/agent-development/logs/trigger_listener.pid
```

### Logs

```
~/Code/Mine/agent-development/logs/trigger_listener_stdout.log
~/Code/Mine/agent-development/logs/watchdog.log
```

---

## Unified Watchdog

All four servers above are watched by a single cron job that runs every 5 minutes:

```
*/5 * * * * /Users/mckerracher.joshua/bin/server-watchdog.sh
```

- Script: `~/bin/server-watchdog.sh`
- Log: `~/Library/Logs/server-watchdog/watchdog.log`

Only logs when something goes wrong or a restart is attempted — no noise when everything is healthy.

### Check watchdog log

```bash
tail -50 ~/Library/Logs/server-watchdog/watchdog.log
```

### Run watchdog manually

```bash
bash ~/bin/server-watchdog.sh
```
