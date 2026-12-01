#!/usr/bin/env bash
# Corre los flows de a uno y en orden: comparten un único emulador.
# Si un flow declara "# fixture: <nombre>", se prepara el emulador antes de correrlo.
# Cada flow se reintenta una vez: el emulador de CI a veces tarda en pintar la app.
set -u
failed=0
for f in .maestro/[0-9]*.yaml; do
  fixture=$(grep -m1 '^# fixture:' "$f" | sed 's/^# fixture: *//' || true)
  if [ -n "$fixture" ]; then
    ./scripts/setup-emulator.sh "$fixture" || { echo "No se pudo preparar '$fixture'"; failed=$((failed+1)); continue; }
  fi
  echo ">> $f"
  if ! maestro test "$f"; then
    echo "Falló $f, reintentando una vez..."
    if ! maestro test "$f"; then
      failed=$((failed+1))
      mkdir -p screenshots
      adb exec-out screencap -p > "screenshots/fail-$(basename "$f" .yaml).png" || true
    fi
  fi
done
echo "Flows fallidos: $failed"
[ "$failed" -eq 0 ] || exit 1
