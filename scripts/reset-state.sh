#!/usr/bin/env bash
# Reset the engagement state files to their seeded form.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="$(cd "${SCRIPT_DIR}/../state" && pwd)"

echo "Resetting engagement state at ${STATE_DIR}"

cat > "${STATE_DIR}/assets.json" <<'JSON'
{
  "schema_version": "1.0",
  "scope": {
    "subnet": "10.42.0.0/24",
    "domain": "lab.local"
  },
  "hosts": []
}
JSON

cat > "${STATE_DIR}/credentials.json" <<'JSON'
{
  "schema_version": "1.0",
  "credentials": []
}
JSON

: > "${STATE_DIR}/engagement.jsonl"

echo "Done."
