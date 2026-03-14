#!/bin/bash
set -e

PROXY_PID_FILE=".proxy.pid"

# Start pfSense proxy on Mac host (required for Docker → LAN routing on macOS)
echo "Starting pfSense proxy on host..."
node pfsense-proxy.js &
echo $! > "$PROXY_PID_FILE"
echo "Proxy started (PID $(cat $PROXY_PID_FILE)) on port 4443"

# Give proxy a moment to bind
sleep 1

# Start docker compose
echo "Starting Docker services..."
docker compose up "$@"

# Cleanup proxy when compose exits
echo "Stopping pfSense proxy..."
kill "$(cat $PROXY_PID_FILE)" 2>/dev/null && rm -f "$PROXY_PID_FILE"
