# 05 — Boot, networking and Incus management (TP5)

## 1. Boot and kernel analysis

Used `systemd-analyze time` and `systemd-analyze plot`, along with kernel and hardware inspection tools. The report records:

| Boot phase | Duration |
| --- | ---: |
| Kernel | 0.904 s |
| Initrd | 4.031 s |
| Userspace | 7.601 s |
| Total (reported) | 12.537 s |

The sum of the rounded phase values differs by 1 ms from the reported total. The graphical target was reached after 6.605 s in userspace. The original timeline SVG was not supplied; these are transcribed measurements, not a regenerated boot trace.

Examined the Debian VM's x86_64 kernel, virtual NVMe disk (120 GiB), EFI/root partitions, loaded OVS module and approximately 3.76 GiB RAM. Because the system used Dracut, `lsinitrd` was used instead of the unavailable `lsinitramfs`; the initrd was reported as 22 MiB.

```bash
systemd-analyze time
uname -r
lscpu
lsblk
lsmod
systemctl is-active systemd-udevd.service
```

Studied kernel interfaces `/sys` and `/proc`, device properties with `udevadm`, and the distinction between block and character devices. IPv4 forwarding was disabled in the measured VM; the container topology used Layer 2 bridging.

## 2. systemd services and cgroups

Inspected targets, service dependencies, slices and scopes. At the captured check, 371 units were loaded and none were failed. Used `systemd-cgtop` to observe CPU, memory and I/O by cgroup.

The assigned ISO download returned HTTP 404. Instead, created a controlled 4 GiB test file in the existing lab web root and made local HTTP requests to Apache after enabling I/O accounting.

| Apache2 metric | Before | During |
| --- | ---: | ---: |
| Tasks | 56 | 56 |
| CPU | 0% | 87.1% |
| Memory | 7.3 M | 1.6 G |
| Input/s | Not shown | 715.3 M |
| Output/s | Not shown | 0 B |

These are single readings as displayed by the tool, not a repeatable throughput benchmark or proof of a performance regression. The test should never be repeated on shared or production systems without resource limits and authorization; no bulk-load script is provided.

## 3. Layered network inspection

Revisited the architecture established in TP2:

| Layer | Inspection |
| --- | --- |
| Physical/virtual device | `ip link`, `lspci`, `udevadm` — Virtio NIC and driver |
| Data link | `ovs-vsctl show`, `ovs-vsctl list-ports`, OVS forwarding database inspection — learned MAC entries mapped to bridge ports |
| Network | `ip addr`, routes, neighbor table — IPv4/IPv6 on the bridge, DHCPv4 and IPv6 RA |
| Configuration | `networkctl`, Netplan status — uplink enslaved, bridge and container NIC routable |
| Transport | `ss -tuna`, `ss -tulnp` — inspected actual listeners after finding lsof unavailable |
| Application | `resolvectl`, `host`, `timedatectl` — successful AAAA resolution and NTP synchronization |

Netplan status displayed an offline state and Open vSwitch warnings despite other observations showing working routing and DNS. The discrepancy was documented rather than treated as proof of an outage.

## 4. Secured Incus UI

The Debian package sources in the lab did not provide the requested UI package. Added a signed vendor repository, inspected package candidates and simulated installation to check for unexpected upgrades/removals before installing the UI. No repository URL or package-version assumption is hardcoded for other systems.

An initial HTTP 404 was resolved by setting the installed UI path in a systemd service drop-in and restarting the Incus service. The [example drop-in](../config/incus-ui.example.conf) reflects that specific lab installation path; verify the correct path for your version.

The HTTPS listener was limited to loopback in the Debian VM. The client's normal local port was already occupied, so an alternate local port was forwarded via SSH.

```mermaid
flowchart LR
    B["Browser<br/>https://localhost:8444/ui/"] -->|"SSH local tunnel"| I["Incus API + UI<br/>127.0.0.1:8443"]
    CERT["Client TLS certificate"] -.-> I
```

The client certificate's public part was trusted by Incus. The client private key was protected in the local certificate store after re-exporting the initial unprotected PFX with a password. Securely verify the server certificate before connection. No certificates, fingerprints or private keys are included.

Incus API access is highly privileged. The exercise used local binding, SSH and certificate authentication, not an Internet-exposed management interface.

## 5. Reference image and instance lifecycle

Published a stopped Debian container as a **private** local reference image (reported size 170.57 MiB). Used the Incus UI to create c3 from that image, then validated with `incus list` and `incus exec c3 -- cat /etc/os-release`.

| Check | Result |
| --- | --- |
| Source | Stopped c2 |
| Image visibility | Private, local |
| Architecture | x86_64 |
| New instance | c3, running |
| Guest OS | Debian forky/sid, as reported |

The actual images and their fingerprints are not published. Before using templates outside a disposable lab, remove secrets, unique machine identities and unauthorized data, and verify any artifact that will be shared.
