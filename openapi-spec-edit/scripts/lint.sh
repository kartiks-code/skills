#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:?usage: lint.sh <openapi-file>}"

echo "Linting: $TARGET"
echo "Ruleset: $SCRIPT_DIR/spectral.yaml"
echo ""

exec npx --yes @stoplight/spectral-cli lint \
  --ruleset "$SCRIPT_DIR/spectral.yaml" \
  "$TARGET"
