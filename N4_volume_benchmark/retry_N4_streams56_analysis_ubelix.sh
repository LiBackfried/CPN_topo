#!/bin/bash
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: bash $0 L CAMPAIGN_DIRECTORY" >&2; exit 1; }
exec bash "$(dirname "${BASH_SOURCE[0]}")/retry_N4_staged_analysis_ubelix.sh" 56 "$@"
