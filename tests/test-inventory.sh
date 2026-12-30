#!/usr/bin/env bash
set -Eeuo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/images" "$tmp/empty"
touch "$tmp/images/idle image.qcow2" "$tmp/images/active.qcow2" \
      "$tmp/images/locked.raw" "$tmp/images/bad.qcow2"

cat > "$tmp/bin/qemu-img" <<'MOCK'
#!/usr/bin/env bash
set -eu
image="${@: -1}"
case "${image##*/}" in
    active.qcow2) echo 'Unexpected attempt to inspect active VM' >&2; exit 99 ;;
    locked.raw) echo 'Mock: write lock unavailable' >&2; exit 1 ;;
    bad.qcow2) printf 'not JSON\n' ;;
    *) jq -n --arg name "${image##*/}" '[{filename:$name,"virtual-size":2048}]' ;;
esac
MOCK
cat > "$tmp/bin/ps" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' 'qemu-system-x86_64 -drive file=active.qcow2'
MOCK
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"

bash "$repo/scripts/inspect-qemu-images.sh" "$tmp/images" > "$tmp/result.json" 2> "$tmp/diagnostics"
jq -e 'length == 1 and .[0].filename == "idle image.qcow2"' "$tmp/result.json" >/dev/null
grep -Fq 'Skipping likely active image:' "$tmp/diagnostics"
grep -Fq 'Skipping unavailable or invalid metadata:' "$tmp/diagnostics"
if grep -Fq 'Unexpected attempt to inspect active VM' "$tmp/diagnostics"; then
    echo 'Active-image skip failed' >&2
    exit 1
fi
bash "$repo/scripts/inspect-qemu-images.sh" "$tmp/empty" | jq -e 'type == "array" and length == 0' >/dev/null
echo 'PASS: whitespace path, active image, lock failure, invalid JSON, empty list'
