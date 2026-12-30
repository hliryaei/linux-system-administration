# Bash examples

These are newly adapted scripts based on the actual lab methods. The complete original `checkup.sh` was not supplied, so the inventory example does not pretend to be that file.

| Script | Purpose |
| --- | --- |
| [inspect-qemu-images.sh](inspect-qemu-images.sh) | Inspect idle QCOW2/raw images, skip likely active images and return JSON |
| [collect-lab-health.sh](collect-lab-health.sh) | Read-only boot, service, resource and network observations |
| [Test inventory](../tests/test-inventory.sh) | Local mock-based regression tests for inventory behavior |

## Usage

Linux, Bash 4.4+, GNU find, ps, jq and qemu-img for the inventory example:

```bash
bash scripts/inspect-qemu-images.sh "$HOME/vm" > image-inventory.json
jq 'length' image-inventory.json
bash scripts/collect-lab-health.sh
```

The inventory's active-image detection is a conservative **heuristic** based on the current user's process command lines. Other users, backing files, aliases, renamed images and race conditions can defeat it. Only inspect images you are authorized to read in a quiescent lab; qemu-img retains normal locking and no force-share/-U is used. It skips failed reads and invalid JSON rather than trying to bypass locks.

Output may include private paths, IP addresses, hostnames or configuration details. Keep it local; review and redact before sharing. Neither script changes services, access rights, or network configuration.

## Validation

Run:

```bash
bash -n scripts/inspect-qemu-images.sh
bash -n scripts/collect-lab-health.sh
bash tests/test-inventory.sh
```

The inventory tests use fake qemu-img and ps commands to exercise whitespace-safe paths, likely active images, lock failures, malformed JSON and empty directories. These are unit-level checks, not a live KVM/Incus integration test. The original coursework report separately documents successful ShellCheck validation of its own script.
