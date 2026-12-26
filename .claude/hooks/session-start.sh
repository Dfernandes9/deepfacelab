#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Install flake8 for linting if missing
if ! command -v flake8 >/dev/null; then
  python3 -I -m pip install flake8
fi

# Install photo_organizer dependencies (flexible pins, compatible with Python 3.13)
pyhashes="$(python3 -I -c 'import sysconfig; print(sysconfig.get_path("purelib"))')/.session-start.sha256"
if ! sha256sum --check --status "$pyhashes" 2>/dev/null; then
  rm -f "$pyhashes"

  python3 -I -m pip install -r photo_organizer/requirements.txt

  sha256sum .claude/hooks/session-start.sh photo_organizer/requirements.txt 2>/dev/null > "$pyhashes" || rm -f "$pyhashes"
fi
