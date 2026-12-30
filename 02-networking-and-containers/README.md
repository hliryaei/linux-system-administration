# 02 — Networking and containers (TP2)

TP2 introduced a new Debian VM while preserving the previous VMs. It became the shared environment for TP2–5.

## 1. Debian and package management

- Provisioned a 4 GiB Debian VM and verified the network with `ip -br addr`.
- Configured direct key-based SSH and confirmed login without the remote account password.
- Practiced account-password updates and protected local sensitive files with restrictive permissions. No password or password-file content is published.
- Checked packages via `dpkg-query -s` and `apt list --installed`.

## 2. Netplan and Open vSwitch

Moved the network-layer configuration from the VM's physical-facing virtual NIC to an Open vSwitch bridge. The uplink interface became a Layer 2 port; the bridge obtained IPv4 through DHCP and IPv6 through router advertisements.

```mermaid
flowchart LR
    NET["Assigned lab VLAN / uplink"] --- NIC["VM uplink interface<br/>L2 port · no IP"]
    NIC --- BR["OVS bridge<br/>DHCPv4 · IPv6 RA"]
    BR --- C0["c0 · eth0"]
    BR --- C1["c1 · eth0"]
    BR --- C2["c2 · eth0"]
```

The report records Open vSwitch 4.0.0 and Netplan 1.2.2 in the lab at the time. See the [anonymized Netplan example](../config/netplan-ovs.example.yaml).

### Safe change workflow

Backed up the existing Netplan file and checked the new configuration with `netplan generate` and `netplan get`. A serial-console problem complicated the change; the original config was temporarily restored, the guest restarted, and the bridge change was finally applied from its working console. This avoided relying solely on an SSH session during a network reconfiguration.

Post-change checks:

```bash
sudo ovs-vsctl show
ip -br addr
ip route
ip -6 route
```

The VM retained reachability. Addresses were on the bridge rather than the uplink, and both default routes used the bridge. Two IPv4 and two IPv6 ICMP echo requests to an external test endpoint succeeded without loss; a fresh SSH login also worked.

## 3. Incus

Installed Incus from Debian packages and checked service status. The report records client and server version 7.0.2. Access was tested after a new group membership session. Membership in administrative Incus groups is highly privileged; restrict it to authorized lab administrators.

During initialization, entering the driver name as the storage **path** caused an error. Accepting the default storage path resolved the issue.

Configured a local directory-backed storage pool and a bridged NIC in the default profile rather than creating another NAT network. Three Debian containers were launched and connected to the existing OVS bridge.

```bash
incus version
incus storage list
incus profile show default
incus list
incus exec c0 -- cat /etc/os-release
```

The report states that c0, c1 and c2 were each running with IPv4/IPv6 addresses on the same VLAN. Two probes from c0 to c1 over IPv4 and two from c0 to c2 over IPv6 returned without loss.

| Test | Sent | Received | Loss |
| --- | ---: | ---: | ---: |
| VM external IPv4 reachability | 2 | 2 | 0% |
| VM external IPv6 reachability | 2 | 2 | 0% |
| c0 → c1 (IPv4) | 2 | 2 | 0% |
| c0 → c2 (IPv6) | 2 | 2 | 0% |

These short checks validate connectivity in the tested scenarios; they are not performance or isolation benchmarks. The original MAC addresses, IP addresses, network names and remote console allocation are not published.
