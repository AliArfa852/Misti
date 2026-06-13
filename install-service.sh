#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_FILE="$SCRIPT_DIR/misti-ui.service"

if [ ! -f "$SERVICE_FILE" ]; then
  echo "Error: misti-ui.service not found in $SCRIPT_DIR"
  exit 1
fi

echo "Installing Misti UI service..."
echo "Make sure you've edited misti-ui.service with your username and paths first!"
echo ""

sudo cp "$SERVICE_FILE" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable misti-ui
sudo systemctl start misti-ui
sudo systemctl status misti-ui
