---
name: external-agent-dispatch
description: Use when about to dispatch an implementer subagent, run parallel independent coding tasks, or execute a plan (superpowers workflows), and the active harness's own quota should be conserved — offers a third executor besides subagent/inline, delegating to external CLI agents (Antigravity agy, Gemini CLI, Codex, Claude) in headless mode. Triggers - dispatch, subagente, implementer, parallel tasks, cuota, quota, rate limit.
---

# External Agent Dispatch

## Overview

Los subagentes consumen la cuota del harness que los despacha. Este servidor tiene CLIs de agentes externos con cuota propia que ejecutan tareas de implementación en modo headless. El harness activo (Claude Code, grok-build, o Codex — el que esté corriendo esta skill) queda como **director y reviewer** (barato); la implementación (cara, muchos turnos) corre en cuota externa, en uno de los otros CLIs instalados.

**Principio:** cuando un flujo pida "dispatch implementer subagent", la tercera opción es despachar a un agente externo con `agent-dispatch`. La coordinación y la revisión NUNCA se delegan: se quedan en esta sesión. `agent-dispatch` nunca despacha Claude Code a sí mismo mientras corre dentro de Claude Code (ver guard de auto-despacho, exit code 7). La detección de host hoy solo reconoce Claude Code y grok-build (variables de entorno confirmadas); corriendo desde Codex, `--executor codex` no está bloqueado por el guard — Codex no expone una señal de entorno detectable para eso.

## When to Use

- Al despachar implementadores en superpowers:subagent-driven-development, superpowers:executing-plans o superpowers:dispatching-parallel-agents
- 2+ tareas independientes con spec completa (task brief)
- El usuario menciona cuota, quota, rate limit, o pide "usar antigravity/gemini/codex/claude"

**When NOT:**
- Revisión de código, decisiones de arquitectura, tareas que requieren contexto de esta sesión → subagente del harness activo o inline
- Ediciones triviales de 1 archivo → inline (el overhead no paga)

## Quick Reference

```bash
{SCRIPTS_DIR}/agent-dispatch \
  --brief /ruta/task-brief.md --dir /ruta/workdir \
  --model "Gemini 3.1 Pro (High)" --timeout 30m
# Ejecutar SIEMPRE con run_in_background; despachos paralelos = workdirs separados (worktrees)
```

`{SCRIPTS_DIR}` es la carpeta `scripts/` junto a este SKILL.md: `${CLAUDE_PLUGIN_ROOT}/scripts` en Claude Code, `${GROK_PLUGIN_ROOT}/scripts` en grok-build, o la ruta absoluta donde está instalado este skill en Codex (no hay variable de plugin-root ahí — usa la ruta real del directorio de este skill).

`agent-dispatch` hace preflight de cuota automático (canary probe, ~10s) antes de despachar; si no hay cuota aborta ANTES de gastar el timeout completo. Para consultar cuota sin despachar: `{SCRIPTS_DIR}/agent-quota [--executor agy|gemini|codex|claude]`.

| Exit code | Significado | Acción |
|---|---|---|
| 0 | Imprime ruta del reporte | Leer reporte, verificar, dispatch reviewer |
| 2 | Corrió sin dejar reporte válido | Tratar como BLOCKED: revisar `.dispatch.log`, re-despachar o escalar |
| 3 | Fallo del CLI | Fallback a subagente del harness activo, o a otro executor |
| 4 | NO_QUOTA (preflight, no se despachó) | Probar otro `--executor`, o fallback a subagente del harness activo |
| 5 | NOT_RESPONDING (preflight) | Igual que 4; revisar el CLI si persiste |
| 6 | AUTH_ERROR (preflight) | Avisar al usuario: requiere login manual del CLI |
| 7 | SELF_DISPATCH (preflight, incluso con `--no-check`) | El executor pedido es el harness activo — usa otro `--executor` |

**Ruteo de modelos** (`agy models` lista los disponibles; `--model` acepta el nombre textual):

| Tarea | Modelo |
|---|---|
| Mecánica, spec completa, 1-2 archivos | `Gemini 3.5 Flash (Medium)` |
| Implementación estándar / multi-archivo | `Gemini 3.1 Pro (High)` |
| Requiere más criterio (sin salir de cuota externa) | `Claude Sonnet 4.6 (Thinking)` |
| Ejecutor alternativo (cuota separada) | `--executor gemini`, `--executor codex`, o `--executor claude` |

## El contrato del brief

El task brief es la única fuente de requisitos (mismo formato que superpowers: contexto, spec exacta, tests, restricciones) y DEBE terminar con la sección de reporte obligatorio: escribir `task-report.md` con primera línea `STATUS: DONE|DONE_WITH_CONCERNS|BLOCKED`, archivos tocados, tests ejecutados con salida, y concerns. El script re-inyecta este contrato en el prompt, pero el brief debe incluirlo igual.

Tras cada despacho: leer el reporte, **verificar con evidencia** (correr los tests tú mismo — los agentes externos alucinan finalización más que Claude), y seguir el loop de review del flujo superpowers activo.

## Common Mistakes

- **Confiar en el exit code de agy**: agy devuelve 0 incluso cuando su print-timeout mata la tarea a medias; la señal fiable es el reporte con STATUS (por eso existe el contrato).
- **Forzar `--executor claude` desde dentro de Claude Code**: es auto-despacho, no ahorra nada — el guard lo bloquea con exit 7, pero no lo intentes ni con `--no-check`.
- **Confiar en el reporte sin correr los tests**: verificación propia siempre; STATUS: DONE no es evidencia.
- **Despachar en foreground**: bloquea la sesión; usar run_in_background y seguir coordinando.
- **Omitir `--timeout`**: el default de agy en print mode es 5m y mata tareas largas a medias.
- **Delegar el review al mismo agente que implementó**: el review va en esta sesión o en otro despacho con modelo distinto.
- **Compartir workdir entre despachos paralelos**: conflictos de escritura; un worktree por despacho (superpowers:using-git-worktrees).
