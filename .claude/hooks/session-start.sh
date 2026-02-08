#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

# Install dependencies based on what exists in the project
if [ -f "$PROJECT_DIR/package-lock.json" ] || [ -f "$PROJECT_DIR/package.json" ]; then
  cd "$PROJECT_DIR"
  npm install
fi

if [ -f "$PROJECT_DIR/requirements.txt" ]; then
  pip install -r "$PROJECT_DIR/requirements.txt"
elif [ -f "$PROJECT_DIR/pyproject.toml" ]; then
  cd "$PROJECT_DIR"
  pip install -e ".[dev]" 2>/dev/null || pip install -e . 2>/dev/null || true
fi

if [ -f "$PROJECT_DIR/Gemfile" ]; then
  cd "$PROJECT_DIR"
  bundle install
fi

if [ -f "$PROJECT_DIR/go.mod" ]; then
  cd "$PROJECT_DIR"
  go mod download
fi

if [ -f "$PROJECT_DIR/Cargo.toml" ]; then
  cd "$PROJECT_DIR"
  cargo fetch
fi
