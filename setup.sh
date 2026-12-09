#!/usr/bin/env bash
# Bootstrap the TaskTracker API development environment.
#
# TP1, Task 5 -- complete the three TODOs below. The script must:
#   * stop on the first error, on an undefined variable, and on a failure
#     inside a pipe                                           (done for you)
#   * log with a timestamp and die with a clear message       (done for you)
#   * accept --python PATH (default python3.12) and --run     (TODO 1)
#   * refuse to run on a Python older than 3.12               (TODO 2)
#   * create .venv if missing, install requirements.txt       (done for you)
#   * start the server when --run was given                   (TODO 3)
#
# Check your work:  ./setup.sh --help ; echo $?      -> 0
#                   ./setup.sh --nope ; echo $?      -> 1
#                   ../verify.sh
set -euo pipefail

PYTHON="python3.12"
RUN_APP="false"

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { log "ERROR: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        --python) [[ $# -ge 2 ]] || die "--python requires an argument"; PYTHON="$2"; shift 2 ;;
        --run)    RUN_APP="true"; shift ;;
        -h|--help) echo "usage: $0 [--python PATH] [--run]"; exit 0 ;;
        *)        die "unknown option: $1" ;;
    esac
done

command -v "$PYTHON" >/dev/null || die "$PYTHON not found"

# TODO 2: fail with a clear message when "$PYTHON" is older than 3.12.
#         Hint: "$PYTHON" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)'
# Verify Python >= 3.12
if ! "$PYTHON" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)'; then
    echo "ERROR: Python 3.12 or newer is required (found $("$PYTHON" --version 2>&1))." >&2
    exit 1
fi
if [[ ! -d .venv ]]; then
  log "creating virtual environment"
  "$PYTHON" -m venv .venv
fi
# shellcheck disable=SC1091
source .venv/bin/activate
pip install --quiet --upgrade pip
pip install --quiet -r requirements.txt
log "dependencies installed: $(pip list 2>/dev/null | wc -l) packages"

# TODO 3: when RUN_APP is "true", log that the server is starting on
#         http://127.0.0.1:5000 and exec the Flask development server.
