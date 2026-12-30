# Configuration examples

These examples are intentionally generalized from the five reports. Do not copy them onto an existing host without reviewing and adapting them. Use a disposable authorized lab, console access and rollback plan.

| File | Purpose |
| --- | --- |
| [ssh.example.conf](ssh.example.conf) | SSH aliases with a dedicated identity and explicit local-only forwarding |
| [netplan-ovs.example.yaml](netplan-ovs.example.yaml) | Layer-2 uplink attached to Open vSwitch; L3 on bridge |
| [incus-profile.example.yaml](incus-profile.example.yaml) | Bridged container NIC and directory-backed pool reference |
| [nginx-jekyll.example.conf](nginx-jekyll.example.conf) | Local-only reverse proxy to a Jekyll dev server |
| [incus-ui.example.conf](incus-ui.example.conf) | Version/path-dependent systemd drop-in for Incus UI |

Replace the example.invalid hostnames and interface names with your authorized lab's details. Original dedicated MAC, addresses and port allocations have been removed. The Netplan example intentionally omits the original fixed bridge MAC; adapt addressing and MAC requirements with your network administrator. It can disrupt SSH if applied incorrectly. Validate merged Netplan configuration and maintain console access.

Incus profiles confer network connectivity to instances; review what networks may be bridged and who can administer them. The nginx example follows local forwarding rather than opening a public listener. Incus UI paths vary by package; verify the installed path, keep the management API on loopback and use trusted certificates. These are illustrative files, not a deployment automation or a tested production configuration.
