# anuarbarrera-plugins

Marketplace personal de AnuarBarrera. Fuente canónica única de los skills,
comandos y scripts propios, consumida por Claude Code, grok-build y Codex —
ningún componente asume que un harness en particular es el que está activo.

## Patrón

Este repo nunca duplica contenido de terceros (los skills de proceso de
`superpowers`, o el servidor MCP `context7`): los consume desde su origen.
Lo propio (comandos, dispatch a agentes externos) vive aquí una sola vez,
en `plugins/`.

Cada harness obtiene un **bridge** que resuelve esta fuente a su convención
nativa:

| Harness | Bridge | Mecanismo |
|---|---|---|
| Claude Code | instalación nativa de plugins | `.claude-plugin/marketplace.json` + `claude plugin install` |
| grok-build | `plugins/grok-superpowers/` | plugin instalable (`.grok-plugin/marketplace.json`) que corre scripts de symlink + memoria + `.mcp.json` |
| Codex | `plugins/codex-superpowers/` | Codex no tiene gestor de plugins — son scripts de symlink + memoria + config MCP que se corren una vez a mano (ver ese directorio) |

**Para agregar un cuarto harness:** replicar la carpeta `codex-superpowers/`
o `grok-superpowers/` (según si el harness nuevo tiene gestor de plugins
propio o no), apuntando sus scripts de sync a la fuente canónica en
`plugins/universal-commands/`, `plugins/external-agent-dispatch/`, y al
plugin `superpowers` cacheado por Claude Code — sin copiar contenido.

## Uso en un servidor nuevo (Claude Code)

```bash
claude plugin marketplace add AnuarBarrera/claude-personal-plugins
claude plugin install external-agent-dispatch@anuarbarrera-plugins
claude plugin install universal-commands@anuarbarrera-plugins
```

## Uso en un servidor nuevo (Codex)

```bash
git clone https://github.com/AnuarBarrera/claude-personal-plugins ~/claude-personal-plugins
~/claude-personal-plugins/plugins/codex-superpowers/scripts/sync-superpowers-skills.sh
~/claude-personal-plugins/plugins/codex-superpowers/scripts/sync-mcp-config.sh
# sync-claude-memory.sh se corre por proyecto, desde dentro de ese proyecto:
cd /ruta/a/mi/proyecto && ~/claude-personal-plugins/plugins/codex-superpowers/scripts/sync-claude-memory.sh
```

## Plugins

- **external-agent-dispatch**: despacha implementadores a agentes CLI
  externos (Antigravity `agy`, Gemini CLI, Codex, Claude) desde el harness
  activo, para conservar la cuota del director.
- **universal-commands**: comandos personales (`generate-client`, `blog`)
  como skills invocables manualmente, fuente única para todos los
  proyectos.
- **grok-superpowers**: puente hacia grok-build — skills de proceso de
  superpowers, `universal-commands`, `external-agent-dispatch`, MCP
  context7, revisión final con Claude Opus, y memoria de repos de Claude
  Code inyectada en solo lectura.
- **codex-superpowers**: puente hacia Codex — mismo contenido que
  `grok-superpowers`, sin gestor de plugins (scripts corridos a mano, ver
  `plugins/codex-superpowers/`).

## Migración desde `delegating-to-external-agents`

Si ya tenías el plugin `delegating-to-external-agents@anuarbarrera-plugins`
instalado en Claude Code antes de este cambio, el nombre viejo sigue
cargando desde su cache local aunque ya no exista en el marketplace. Migra
a mano:

```bash
claude plugin marketplace update anuarbarrera-plugins
claude plugin uninstall delegating-to-external-agents@anuarbarrera-plugins
claude plugin install external-agent-dispatch@anuarbarrera-plugins
```

## Licencia

[Apache License 2.0](LICENSE)
