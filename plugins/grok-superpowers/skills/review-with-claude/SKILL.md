---
name: review-with-claude
description: Use before finishing a task or handing off work, when you want a final independent review from Claude Opus without spending Claude Code quota automatically. Invoke manually via /review-with-claude — never automatically. Triggers - revision final, review with claude, second opinion, opus review.
argument-hint: "[qué revisar: ruta del diff, descripción de la tarea, o vacío para usar el diff actual]"
---

# Review with Claude

## Overview

Esta sesión corre sobre un modelo gratuito (Nemotron) para conservar cuota de Claude Code. Antes de dar por terminada una tarea no trivial, se puede pedir una segunda opinión a Claude Opus vía el CLI `claude` instalado localmente, en modo headless y **solo lectura** — Opus revisa, nunca edita.

**Principio:** esta skill se invoca manualmente (`/review-with-claude`), nunca desde un hook automático. Cada invocación gasta cuota real de Claude Code — el usuario decide cuándo vale la pena.

## When to Use

- Antes de considerar terminada una tarea de complejidad media/alta hecha con Nemotron
- Cuando el usuario pide explícitamente "revisa esto con Claude" / "segunda opinión"
- Antes de un commit/PR que toque lógica no trivial

**When NOT:**
- Ediciones triviales de 1 archivo, typos, cambios mecánicos → no vale la cuota
- Nunca disparar automáticamente al final de cada turno (rompe el propósito de usar un modelo gratuito)

## Quick Reference

```bash
claude -p "Revisa el siguiente trabajo. Contexto: <qué se hizo y por qué>. \
Diff/archivos relevantes: <pega el diff o lista de archivos con rutas>. \
Reporta: bugs de correctnes, riesgos de seguridad, y si el enfoque es razonable. \
No hace falta que sea exhaustivo en estilo, enfócate en correctness." \
  --model opus \
  --permission-mode plan \
  --output-format json
```

`--permission-mode plan` fuerza modo solo-lectura: Opus puede leer archivos y correr comandos de solo-lectura, pero no puede editar nada. `--output-format json` da una respuesta estructurada fácil de parsear (`result` trae el texto final).

## El contrato del prompt

Para que la revisión sea útil, el prompt a Claude DEBE incluir:
1. **Contexto**: qué se intentó hacer y por qué (una o dos frases).
2. **El diff o los archivos exactos** a revisar — rutas absolutas o el diff completo, no solo un resumen. Claude no tiene el historial de esta sesión de Nemotron.
3. **Qué se espera de vuelta**: bugs de correctness, riesgos, y si el enfoque es razonable — no pedir estilo/formato salvo que importe.

Si el cambio es grande, preferir pasar rutas de archivo (`--add-dir` si hace falta acceso fuera del cwd) en vez de pegar diffs gigantes en el prompt.

## Después de la revisión

Leer el campo `result` del JSON devuelto. Si Opus señala problemas, decidir si se corrigen ahora (con Nemotron, en esta misma sesión) o se documentan como pendientes — la corrección NUNCA se delega de vuelta a Claude automáticamente, eso requeriría otra invocación manual.

## Common Mistakes

- **No incluir el diff/archivos reales**: Claude no ve el scrollback de esta sesión de grok-build; sin contexto concreto, la revisión es genérica e inútil.
- **Usar un permission-mode distinto de `plan`**: cualquier otro modo permite que Opus edite archivos, lo cual rompe el propósito de "revisión, no implementación".
- **Invocar esta skill en cada turno**: gasta cuota de Claude sin necesidad — resérvala para hitos reales.
- **Tratar el resultado como verdad absoluta**: es una segunda opinión, no un oráculo — evaluar los hallazgos con criterio antes de aplicarlos.
