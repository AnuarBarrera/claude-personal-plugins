# codex-superpowers

Puente hacia Codex CLI: mismo contenido que `grok-superpowers` (skills de
proceso de superpowers, `universal-commands`, `external-agent-dispatch`,
MCP context7), pero Codex no tiene gestor de plugins — estos scripts se
corren a mano.

## Uso

```bash
plugins/codex-superpowers/scripts/sync-superpowers-skills.sh   # symlinkea skills a ~/.codex/skills/
plugins/codex-superpowers/scripts/sync-mcp-config.sh           # agrega context7 a ~/.codex/config.toml
```

`sync-claude-memory.sh` se corre por proyecto, desde dentro de ese proyecto
(escribe un bloque delimitado en `AGENTS.md`, preservando contenido escrito
a mano):

```bash
cd /ruta/a/mi/proyecto
/ruta/a/claude-personal-plugins/plugins/codex-superpowers/scripts/sync-claude-memory.sh
```

**Aviso:** si `AGENTS.md` está trackeado en git en tu proyecto (a diferencia
de `.claude/CLAUDE.local.md` de grok, que suele estar en `.gitignore`),
el bloque de memoria sincronizado podría terminar commiteado/pusheado. El
script avisa por stderr si detecta que el archivo está trackeado, pero
revisa antes de hacer commit si el contenido es sensible.
