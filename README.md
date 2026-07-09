# anuarbarrera-plugins

Marketplace personal de Claude Code plugins. Contiene skills propios para
que sigan disponibles en cualquier servidor donde instale Claude Code.

## Uso en un servidor nuevo

```bash
claude plugin marketplace add AnuarBarrera/claude-personal-plugins
claude plugin install delegating-to-external-agents@anuarbarrera-plugins
```

## Plugins

- **delegating-to-external-agents**: despacha implementadores a agentes CLI
  externos (Antigravity `agy`, Gemini CLI, Codex) para conservar cuota de
  Claude Code.
