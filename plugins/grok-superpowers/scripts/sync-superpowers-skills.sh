#!/bin/sh
# Symlinkea los skills de proceso de superpowers (instalados para Claude Code)
# hacia ~/.grok/skills/, resolviendo siempre la version mas reciente instalada.
set -eu

SUPERPOWERS_BASE="$HOME/.claude/plugins/cache/claude-plugins-official/superpowers"
GROK_SKILLS_DIR="$HOME/.grok/skills"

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

if [ ! -d "$SUPERPOWERS_BASE" ]; then
  echo "superpowers no esta instalado en $SUPERPOWERS_BASE, nada que sincronizar" >&2
  exit 0
fi

LATEST_VERSION=$(ls "$SUPERPOWERS_BASE" | sort -V | tail -n 1)
SRC_SKILLS_DIR="$SUPERPOWERS_BASE/$LATEST_VERSION/skills"

if [ ! -d "$SRC_SKILLS_DIR" ]; then
  echo "no se encontro skills/ en $SRC_SKILLS_DIR" >&2
  exit 1
fi

mkdir -p "$GROK_SKILLS_DIR"

for skill in $SKILLS; do
  src="$SRC_SKILLS_DIR/$skill"
  dst="$GROK_SKILLS_DIR/$skill"
  if [ ! -d "$src" ]; then
    echo "aviso: skill '$skill' no existe en superpowers $LATEST_VERSION, se omite" >&2
    continue
  fi
  [ -L "$dst" ] && rm "$dst"
  ln -s "$src" "$dst"
  echo "sincronizado: $skill -> $src"
done

echo "superpowers $LATEST_VERSION sincronizado en $GROK_SKILLS_DIR"
