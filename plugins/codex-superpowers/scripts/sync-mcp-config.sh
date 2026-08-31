#!/bin/sh
# Agrega el servidor MCP context7 a ~/.codex/config.toml de forma idempotente,
# sin tocar el resto del archivo (modelo, reasoning effort, u otras claves).
set -eu

CONFIG_FILE="$HOME/.codex/config.toml"
mkdir -p "$(dirname "$CONFIG_FILE")"
touch "$CONFIG_FILE"

if grep -q '^\[mcp_servers\.context7\]' "$CONFIG_FILE"; then
  echo "context7 ya esta configurado en $CONFIG_FILE, nada que hacer"
  exit 0
fi

{
  printf '\n[mcp_servers.context7]\n'
  printf 'command = "npx"\n'
  printf 'args = ["-y", "@upstash/context7-mcp"]\n'
} >> "$CONFIG_FILE"

echo "context7 agregado a $CONFIG_FILE"
