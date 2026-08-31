#!/usr/bin/env bash
# lib-host.sh — detecta el harness que esta ejecutando este script, cuando sea posible.
#
# Senal usada: variables de entorno que cada plugin manager inyecta al correr
# scripts de un plugin instalado. Confirmadas por evidencia directa en este
# repo: CLAUDE_PLUGIN_ROOT (Claude Code, usado en SKILL.md de este mismo
# plugin) y GROK_PLUGIN_ROOT (grok-build, usado en hooks.json de
# grok-superpowers). Codex no inyecta ninguna senal equivalente hoy — no
# tiene gestor de plugins — asi que nunca se reporta como host aqui.
#
# Uso: source "$(dirname "${BASH_SOURCE[0]}")/lib-host.sh"
#      current_host   # imprime: claude | grok | unknown

current_host() {
  if [[ -n "${CLAUDE_PLUGIN_ROOT:-}" ]]; then
    echo "claude"
  elif [[ -n "${GROK_PLUGIN_ROOT:-}" ]]; then
    echo "grok"
  else
    echo "unknown"
  fi
}
