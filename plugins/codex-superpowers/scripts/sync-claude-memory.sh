#!/bin/sh
# Escribe la memoria de Claude Code para este repo dentro de un bloque delimitado
# en AGENTS.md (que Codex carga automaticamente), sin pisar contenido
# escrito a mano en el resto del archivo.
#
# A diferencia de grok-build, Codex no tiene un archivo "local" separado
# (equivalente a CLAUDE.local.md) para memoria generada: AGENTS.md es EL
# archivo que Codex descubre, y en muchos repos ya tiene contenido escrito
# a mano. Por eso esta variante inserta/actualiza solo el bloque delimitado
# por los marcadores BEGIN/END, preservando todo lo demas.
set -eu

BEGIN_MARK="<!-- BEGIN claude-memory-sync (generado, no editar a mano) -->"
END_MARK="<!-- END claude-memory-sync -->"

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
TARGET_FILE="$CWD/AGENTS.md"

if [ ! -f "$MEMORY_FILE" ]; then
  echo "sin memoria de Claude Code para $CWD ($MEMORY_FILE no existe), nada que sincronizar" >&2
  exit 0
fi

BLOCK=$(
  printf '%s\n' "$BEGIN_MARK"
  printf '# Memoria de Claude Code para este repo (solo lectura, fuente: %s)\n\n' "$MEMORY_FILE"
  cat "$MEMORY_FILE"
  for f in "$MEMORY_DIR"/*.md; do
    base=$(basename "$f")
    [ "$base" = "MEMORY.md" ] && continue
    [ -f "$f" ] || continue
    printf '\n---\n### %s\n\n' "$base"
    cat "$f"
  done
  printf '%s\n' "$END_MARK"
)

touch "$TARGET_FILE"

if git -C "$CWD" ls-files --error-unmatch "$(basename "$TARGET_FILE")" >/dev/null 2>&1; then
  echo "aviso: $TARGET_FILE esta trackeado en git en este repo — el bloque de memoria sincronizado podria terminar commiteado/pusheado si no esta en .gitignore. Revisa antes de commitear." >&2
fi

if grep -qF "$BEGIN_MARK" "$TARGET_FILE"; then
  export BLOCK
  if awk '
    BEGIN { skipping = 0 }
    /<!-- BEGIN claude-memory-sync \(generado, no editar a mano\) -->/ { print ENVIRON["BLOCK"]; skipping = 1; next }
    /<!-- END claude-memory-sync -->/ && skipping { skipping = 0; next }
    skipping { next }
    { print }
    END { if (skipping) exit 1 }
  ' "$TARGET_FILE" > "$TARGET_FILE.tmp"; then
    mv "$TARGET_FILE.tmp" "$TARGET_FILE"
  else
    rm -f "$TARGET_FILE.tmp"
    echo "ERROR: $TARGET_FILE tiene un marcador BEGIN sin END correspondiente (archivo posiblemente corrupto/truncado) — abortando sin modificar el archivo. Revisa manualmente." >&2
    exit 1
  fi
  unset BLOCK
else
  printf '\n%s\n' "$BLOCK" >> "$TARGET_FILE"
fi

echo "sincronizado: $TARGET_FILE ($(wc -l < "$TARGET_FILE") lineas)"
