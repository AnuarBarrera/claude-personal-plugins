#!/bin/sh
# Escribe la memoria de Claude Code para este repo en .claude/CLAUDE.local.md,
# que grok-build carga automaticamente al prompt (mismo mecanismo que AGENTS.md).
#
# grok-build's SessionStart hooks son "observe": ignoran el stdout del hook,
# asi que no se puede inyectar additionalContext desde un hook. La unica via
# nativa para meter contexto de proyecto es un archivo real que su descubridor
# de AGENTS.md/CLAUDE.md reconozca (crates/codegen/xai-grok-agent/src/prompt/agents_md.rs).
# Este script regenera ese archivo; puede correr como hook SessionStart (best-effort,
# side-effect only) o a mano antes de abrir sesion.
set -eu

if [ -t 0 ]; then
  CWD=$(pwd)
else
  INPUT=$(cat)
  CWD=$(printf '%s' "$INPUT" | python3 -c "import json,sys
try:
    d = json.load(sys.stdin)
    print(d.get('cwd') or d.get('workspaceRoot') or '')
except Exception:
    print('')
" 2>/dev/null || true)
  [ -z "$CWD" ] && CWD=$(pwd)
fi

HASH=$(printf '%s' "$CWD" | sed 's#/#-#g')
MEMORY_FILE="$HOME/.claude/projects/$HASH/memory/MEMORY.md"
MEMORY_DIR="$HOME/.claude/projects/$HASH/memory"
TARGET_DIR="$CWD/.claude"
TARGET_FILE="$TARGET_DIR/CLAUDE.local.md"

if [ ! -f "$MEMORY_FILE" ]; then
  echo "sin memoria de Claude Code para $CWD ($MEMORY_FILE no existe), nada que sincronizar" >&2
  exit 0
fi

mkdir -p "$TARGET_DIR"

{
  printf '<!-- generado por grok-superpowers/sync-claude-memory.sh, no editar a mano -->\n'
  printf '# Memoria de Claude Code para este repo (solo lectura, fuente: %s)\n\n' "$MEMORY_FILE"
  cat "$MEMORY_FILE"
  for f in "$MEMORY_DIR"/*.md; do
    base=$(basename "$f")
    [ "$base" = "MEMORY.md" ] && continue
    [ -f "$f" ] || continue
    printf '\n---\n### %s\n\n' "$base"
    cat "$f"
  done
} > "$TARGET_FILE"

echo "sincronizado: $TARGET_FILE ($(wc -l < "$TARGET_FILE") lineas)"
