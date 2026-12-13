#!/bin/bash
set -euo pipefail
[[ $# == 0 ]] || { echo "Usage: bash $0" >&2; exit 1; }
exec bash "$(dirname "${BASH_SOURCE[0]}")/submit_N4_staged_expansion_ubelix.sh" 72
