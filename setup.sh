#!/usr/bin/env bash
# Local Smart-Phoenix setup wrapper. This checkout does not fetch upstream PhoneBox releases.
# Usage: ./setup.sh [--autostart] [--apk] [--serial <device-id>]
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$root/scripts/install.sh" "$@"
