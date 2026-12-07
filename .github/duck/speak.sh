#!/usr/bin/env bash
# duck.speak()
set -euo pipefail

README="${README:-README.md}"
ENC="${ENC:-.github/duck/final.enc}"
OUT="${OUT:-pato-borracho.svg}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
OUTPUT="${GITHUB_OUTPUT:-/dev/null}"

limpia() { tr -d '\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }
valor() {
  grep -m1 -o "$1:[[:space:]]*.*" "$README" \
    | sed "s/^$1:[[:space:]]*//" | limpia | sed 's/^"//; s/"$//' || true
}

EXPECTED="$(valor Expected)"
RECEIVED="$(valor Received)"
MSG="$(printf '%s\n' "${COMMIT_MSG:-}" | head -n1 | limpia)"

falla() {
  printf '✕ duck.speak()\n\n  Expected: "%s"\n  Received: null\n' "$EXPECTED"
  exit 1
}

# Ha arreglado el pato en vez de aceptar el null
if [ "$EXPECTED" = "quack" ] && [ "$RECEIVED" = "quack" ]; then
  texto='Has hecho que el pato diga quack. Qué tierno. El pato no habla, has hablado tú por él.'
  printf '✓ duck.speak()\n\n%s\n' "$texto"
  printf '### ✓ duck.speak()\n\n%s\n' "$texto" >> "$SUMMARY"
  exit 0
fi

[ "$EXPECTED" = "null" ] || falla

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
if ! openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:null:$MSG" -in "$ENC" -out "$TMP" 2>/dev/null \
   || [ "$(head -c 4 "$TMP")" != "<svg" ]; then
  falla
fi

mv "$TMP" "$OUT"
trap - EXIT
if ! grep -q "$OUT" "$README"; then
  { printf '<p align="center"><img src="%s" width="720" alt="El pato, por fin"></p>\n\n' "$OUT"; cat "$README"; } > "$README.new"
  mv "$README.new" "$README"
fi
printf '✓ duck.speak()\n'
printf '### ✓ duck.speak()\n' >> "$SUMMARY"
echo "premio=true" >> "$OUTPUT"
