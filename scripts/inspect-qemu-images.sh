#!/usr/bin/env bash
# Read-only lab inventory. Keep normal qemu-img locking; never force-share.
set -Eeuo pipefail

if (( $# != 1 )); then
    printf 'Usage: %s IMAGE_DIRECTORY\n' "${0##*/}" >&2
    exit 2
fi
for tool in find ps id jq qemu-img mktemp; do
    command -v "$tool" >/dev/null || { printf 'Missing dependency: %s\n' "$tool" >&2; exit 1; }
done
[[ -d "$1" ]] || { printf 'Directory not found: %s\n' "$1" >&2; exit 2; }
root=$(cd -- "$1" && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

# Check full arguments rather than PID-only output. This is not a lock guarantee.
processes=$(ps -u "$(id -u)" -o args=)
find "$root" -type f \( -iname '*.qcow2' -o -iname '*.raw' \) -print0 > "$tmp/paths"
: > "$tmp/fragments.json"

is_likely_active() {
    local line base="${1##*/}"
    while IFS= read -r line; do
        if [[ "$line" == *qemu-system* && "$line" == *"$base"* ]]; then
            return 0
        fi
    done <<< "$processes"
    return 1
}

while IFS= read -r -d '' image; do
    if is_likely_active "$image"; then
        printf 'Skipping likely active image: %s\n' "$image" >&2
        continue
    fi
    if qemu-img info --output=json --backing-chain "$image" > "$tmp/current.json" &&
        jq -e 'type == "array"' "$tmp/current.json" >/dev/null 2>&1; then
        jq -c '.' "$tmp/current.json" >> "$tmp/fragments.json"
    else
        printf 'Skipping unavailable or invalid metadata: %s\n' "$image" >&2
    fi
done < "$tmp/paths"

jq -s 'add // []' "$tmp/fragments.json"
