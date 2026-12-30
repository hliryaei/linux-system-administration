#!/usr/bin/env bash
# Read-only observations. Output may be sensitive; do not commit it.
set -u

run() {
    local status
    printf '\n-- %s --\n' "$*"
    if ! command -v "$1" >/dev/null; then
        printf 'Unavailable: %s\n' "$1"
        return 0
    fi
    "$@"
    status=$?
    if (( status != 0 )); then
        printf 'Check returned status %d; inspect the local environment.\n' "$status" >&2
    fi
}

run uname -r
run systemd-analyze time
run systemctl --failed --no-pager
run uptime
run free -h
run nproc
run ip -br addr
run ip route
run ip -6 route
run ss -tuln
run timedatectl
run incus list -c ns
