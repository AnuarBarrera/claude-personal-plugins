# anuarbarrera-plugins

Marketplace personal de Claude Code plugins. Contiene skills propios para
que sigan disponibles en cualquier servidor donde instale Claude Code.

## Uso en un servidor nuevo

```bash
claude plugin marketplace add AnuarBarrera/claude-personal-plugins
claude plugin install external-agent-dispatch@anuarbarrera-plugins
```

## Plugins

- **external-agent-dispatch**: despacha implementadores a agentes CLI
  externos (Antigravity `agy`, Gemini CLI, Codex, Claude) desde el harness
  activo, para conservar la cuota del director.
