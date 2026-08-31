#!/bin/sh
# Symlinkea hacia ~/.codex/skills/:
#  - los skills de proceso de superpowers (instalados para Claude Code),
#    resolviendo siempre la version mas reciente instalada
#  - los comandos universales y external-agent-dispatch de este mismo marketplace
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../.." && pwd)
if [ ! -d "$REPO_ROOT/plugins/universal-commands" ]; then
  # El plugin puede correr desde una copia instalada (ej. un plugin manager
  # que copia en vez de symlinkear), donde REPO_ROOT no es el checkout del
  # repo. Fallback: el clone completo que usa Claude Code como marketplace.
  FALLBACK_ROOT="$HOME/.claude/plugins/marketplaces/anuarbarrera-plugins"
  if [ -d "$FALLBACK_ROOT/plugins/universal-commands" ]; then
    REPO_ROOT="$FALLBACK_ROOT"
  else
    echo "aviso: no se encontro plugins/universal-commands ni en '$REPO_ROOT' ni en '$FALLBACK_ROOT' - se omiten universal-commands y external-agent-dispatch" >&2
    REPO_ROOT=""
  fi
fi

SUPERPOWERS_BASE="$HOME/.claude/plugins/cache/claude-plugins-official/superpowers"
CODEX_SKILLS_DIR="$HOME/.codex/skills"

# Solo skills de proceso, agnosticos de herramienta (sin dependencias de
# tools exclusivas de Claude Code como Artifact/TaskCreate/ExitPlanMode).
SKILLS="
using-superpowers
brainstorming
systematic-debugging
test-driven-development
writing-plans
executing-plans
subagent-driven-development
requesting-code-review
receiving-code-review
verification-before-completion
finishing-a-development-branch
using-git-worktrees
dispatching-parallel-agents
writing-skills
"

mkdir -p "$CODEX_SKILLS_DIR"

if [ -d "$SUPERPOWERS_BASE" ]; then
  LATEST_VERSION=$(ls "$SUPERPOWERS_BASE" | sort -V | tail -n 1)
  SRC_SKILLS_DIR="$SUPERPOWERS_BASE/$LATEST_VERSION/skills"

  if [ ! -d "$SRC_SKILLS_DIR" ]; then
    echo "no se encontro skills/ en $SRC_SKILLS_DIR" >&2
    exit 1
  fi

  for skill in $SKILLS; do
    src="$SRC_SKILLS_DIR/$skill"
    dst="$CODEX_SKILLS_DIR/$skill"
    if [ ! -d "$src" ]; then
      echo "aviso: skill '$skill' no existe en superpowers $LATEST_VERSION, se omite" >&2
      continue
    fi
    [ -L "$dst" ] && rm "$dst"
    ln -s "$src" "$dst"
    echo "sincronizado: $skill -> $src"
  done
  echo "superpowers $LATEST_VERSION sincronizado en $CODEX_SKILLS_DIR"
else
  echo "superpowers no esta instalado en $SUPERPOWERS_BASE, se omiten sus skills" >&2
fi

LINKED_COUNT=0
if [ -n "$REPO_ROOT" ]; then
  for skill in universal-commands/skills/generate-client universal-commands/skills/blog external-agent-dispatch/skills/external-agent-dispatch; do
    src="$REPO_ROOT/plugins/$skill"
    dst="$CODEX_SKILLS_DIR/$(basename "$skill")"
    if [ ! -d "$src" ]; then
      echo "aviso: '$src' no existe, se omite" >&2
      continue
    fi
    [ -L "$dst" ] && rm "$dst"
    ln -s "$src" "$dst"
    echo "sincronizado: $(basename "$skill") -> $src"
    LINKED_COUNT=$((LINKED_COUNT + 1))
  done
fi

if [ "$LINKED_COUNT" -gt 0 ]; then
  echo "universal-commands y external-agent-dispatch sincronizados en $CODEX_SKILLS_DIR ($LINKED_COUNT de 3 skills)"
else
  echo "aviso: no se sincronizo ningun skill de universal-commands/external-agent-dispatch" >&2
fi
