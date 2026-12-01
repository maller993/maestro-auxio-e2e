#!/usr/bin/env bash
# Corre los flows de a uno y en orden: comparten un único emulador.
# Si un flow declara "# fixture: <nombre>", se prepara el emulador antes de correrlo.
# Cada flow se reintenta una vez: el emulador de CI a veces tarda en pintar la app.
set -u
failed=0
mkdir -p screenshots maestro-debug reports
for f in .maestro/[0-9]*.yaml; do
  name=$(basename "$f" .yaml)
  fixture=$(grep -m1 '^# fixture:' "$f" | sed 's/^# fixture: *//' || true)
  if [ -n "$fixture" ]; then
    ./scripts/setup-emulator.sh "$fixture" || { echo "No se pudo preparar '$fixture'"; failed=$((failed+1)); continue; }
  fi
  echo ">> $f"
  adb logcat -c || true
   if ! maestro test --format junit --output "reports/$name.xml" --debug-output "maestro-debug/$name" "$f"; then
    echo "Falló $f, reintentando una vez..."
    if ! maestro test --format junit --output "reports/$name-retry.xml" --debug-output "maestro-debug/$name-retry" "$f"; then
      failed=$((failed+1))
      adb exec-out screencap -p > "screenshots/fail-$name.png" || true
      adb logcat -d > "screenshots/logcat-$name.txt" || true
      adb shell pidof org.oxycblt.auxio > "screenshots/pid-$name.txt" || echo "app NO esta corriendo" > "screenshots/pid-$name.txt"
    else
      echo "$name" >> reports/flaky.txt
      adb logcat -d > "screenshots/logcat-$name-flaky.txt" || true
    fi
  fi
done
echo "Flows fallidos: $failed"
[ "$failed" -eq 0 ] || exit 1
