#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${1:-}"
if [[ -z "$APP_DIR" ]]; then
  echo "usage: ./scripts/run_checks.sh apps/<slug>"
  exit 1
fi

if [[ ! -d "$APP_DIR" ]]; then
  echo "app dir does not exist: $APP_DIR"
  exit 1
fi

echo "[check] app dir: $APP_DIR"

test -f "$APP_DIR/SPEC.md"
test -f "$APP_DIR/README.md"

if [[ -f "$APP_DIR/package.json" ]]; then
  echo "[check] package.json detected"
  pushd "$APP_DIR" >/dev/null

  if command -v npm >/dev/null 2>&1; then
    npm install --no-fund --no-audit || npm install
  else
    echo "npm not found"
    exit 1
  fi

  python3 - <<'PY'
import json
from pathlib import Path
pkg = json.loads(Path("package.json").read_text())
scripts = pkg.get("scripts", {})
required_any = {"build", "test", "lint"}
if not scripts:
    raise SystemExit("package.json exists but has no scripts")
if not any(k in scripts for k in required_any):
    raise SystemExit("package.json must include at least one of: build, test, lint")
print("package scripts ok:", ", ".join(sorted(scripts.keys())))
PY

  if npm run | grep -q " lint"; then npm run lint; fi
  if npm run | grep -q " test"; then npm test; fi
  if npm run | grep -q " build"; then npm run build; fi

  popd >/dev/null
  echo "[check] package app passed"
  exit 0
fi

if [[ -x "$APP_DIR/check.sh" ]]; then
  echo "[check] custom check.sh detected"
  (cd "$APP_DIR" && ./check.sh)
  echo "[check] custom static app passed"
  exit 0
fi

echo "[check] static fallback validation"
test -f "$APP_DIR/index.html"
if [[ ! -f "$APP_DIR/app.js" && ! -f "$APP_DIR/main.js" && ! -f "$APP_DIR/script.js" ]]; then
  echo "static app must include one of app.js, main.js, script.js"
  exit 1
fi

echo "[check] fallback static app passed"
