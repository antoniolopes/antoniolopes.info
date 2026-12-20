#!/bin/bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

CONFIG_FILE="$HOME/.config/homepage-deploy.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "❌ Configuration file not found: $CONFIG_FILE"
    exit 1
fi

source "$CONFIG_FILE"

# Always deploy relative to the script's location
LOCAL_DIR="$(cd "$(dirname "$0")" && pwd)"

# --------------------------------------------------
# Arguments
# --------------------------------------------------

DRY_RUN=false

case "${1:-}" in
    --dry-run)
        DRY_RUN=true
        ;;
    "")
        ;;
    *)
        echo "Usage: $0 [--dry-run]"
        exit 1
        ;;
esac

# --------------------------------------------------
# Build
# --------------------------------------------------

if ! command -v sass >/dev/null 2>&1; then
    echo "❌ Sass is not installed or is not on PATH. Install it with: npm install -g sass" >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "❌ Python 3 is required to prepare the versioned deployment files. Install Python 3 and ensure python3 is on PATH." >&2
    exit 1
fi

echo "🎨 Compiling SCSS into CSS..."
if ! sass --no-source-map "$LOCAL_DIR/css/index.scss" "$LOCAL_DIR/css/index.css"; then
    echo "❌ SCSS compilation failed. Deployment stopped." >&2
    exit 1
fi

# Version stylesheets in a temporary upload copy, leaving source HTML unchanged.
BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/homepage-deploy.XXXXXX")"
trap 'rm -rf -- "$BUILD_DIR"' EXIT

echo "📦 Preparing deployment with versioned CSS..."
if ! python3 - "$LOCAL_DIR" "$BUILD_DIR" <<'PY'
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import re
import shutil
import sys

source, build = map(Path, sys.argv[1:])
shutil.copytree(source, build, dirs_exist_ok=True, ignore=shutil.ignore_patterns(
    '.git', '.DS_Store', '.env', 'node_modules', 'deploy.sh'))
stylesheet = build / 'css/index.css'
version = datetime.now(timezone.utc).strftime('%Y%m%d%H%M%S') + '-' + hashlib.sha256(stylesheet.read_bytes()).hexdigest()[:12]
count = 0
for page in build.rglob('*'):
    if not page.is_file() or page.suffix not in {'.html', '.shtml'}:
        continue
    html = page.read_text(encoding='utf-8')
    updated, matches = re.subn(r'(?P<prefix>\bhref=[\"\x27])/css/index\.css(?:\?[^\"\x27]*)?(?P<quote>[\"\x27])',
        lambda match: match['prefix'] + '/css/index.css?v=' + version + match['quote'], html)
    if matches:
        page.write_text(updated, encoding='utf-8')
        count += matches
if not count:
    raise SystemExit('No stylesheet links found to version.')
print(f'CSS version: {version} ({count} stylesheet links updated)')
PY
then
    echo "❌ Preparing versioned deployment files failed. Deployment stopped." >&2
    exit 1
fi

# --------------------------------------------------
# Deployment
# --------------------------------------------------

echo "======================================"
echo "🚀 Homepage Deployment"
echo "======================================"
echo "Host:   $FTP_HOST"
echo "Remote: $REMOTE_DIR"
echo "Local:  $LOCAL_DIR"
echo ""

MIRROR_OPTIONS=(
    --reverse
    --verbose
    --only-newer
    --parallel=4
    --exclude-glob=.git/
    --exclude-glob=.DS_Store
    --exclude-glob=.env
    --exclude-glob=node_modules/
    --exclude-glob=deploy.sh
)

if [[ "$DRY_RUN" == true ]]; then
    echo "🔍 DRY RUN: No files will be uploaded."
    MIRROR_OPTIONS+=(--dry-run)
else
    echo "📤 Uploading files..."
fi

# Convert options array to a command string
printf -v MIRROR_ARGS '%s ' "${MIRROR_OPTIONS[@]}"

lftp -u "$FTP_USER","$FTP_PASS" \
     -p "$FTP_PORT" \
     "ftp://$FTP_HOST" <<EOF

set ftp:ssl-force true
set ftp:ssl-protect-data true
set ssl:verify-certificate true
set net:max-retries 2

mirror $MIRROR_ARGS "$BUILD_DIR" "$REMOTE_DIR"

bye
EOF

echo ""
echo "✅ Deployment completed!"
