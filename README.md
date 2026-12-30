# Linux System Administration Labs

Five connected university labs covering virtual infrastructure, network engineering, Linux services, identity and access, observability and container management.

**Context:** UPSSITECH STRI (Networks & Telecommunications), 2026–2027 · Practical coursework documented by Hossein Liryaei.

## Architecture

```mermaid
flowchart TD
    CLIENT["macOS workstation<br/>SSH / web / remote desktop"] -->|VPN| HYP["KVM hypervisor"]
    HYP --> DEB["Debian VM · TP1"]
    HYP --> UB["Ubuntu Desktop VM · TP1"]
    HYP --> HOST["Debian administration VM · TP2–5"]
    CLIENT -.->|"SSH / SPICE tunnel"| UB
    CLIENT -.->|"SSH / local forwarding"| HOST
    HOST --> OVS["Open vSwitch bridge<br/>Netplan / systemd-networkd"]
    OVS --> C0["Incus c0"]
    OVS --> C1["Incus c1<br/>PAM sandbox"]
    OVS --> C2["Incus c2<br/>Image source"]
    OVS --> J["Jekyll container<br/>nginx → local Jekyll"]
    OVS --> C3["Incus c3 · TP5<br/>Local reference image"]
    HOST --> WEB["Apache2 · static + Python CGI"]
    HOST --> UI["Incus UI · loopback HTTPS<br/>Client certificate"]
```

The VMs and containers used the university laboratory network. The diagram abstracts its real hostnames, addresses, identifiers and access details. Components were introduced progressively; not all containers ran simultaneously.

## Project stages

| Stage | What was implemented and investigated | Selected observed result |
| --- | --- | --- |
| [01 — Virtualization and remote access](01-virtualization-and-remote-access/README.md) | OpenVPN, dual-stack routing and DNS, ED25519 SSH, KVM, SPICE, remote desktop | Two VMs accessible; SPICE tunnel fixed by targeting IPv6 loopback |
| [02 — Networking and containers](02-networking-and-containers/README.md) | Debian, APT, Netplan, Open vSwitch, Incus, bridged containers | Three running containers; IPv4/IPv6 ping tests with 0% packet loss |
| [03 — Processes, permissions and web](03-processes-permissions-and-web/README.md) | Bash, ShellCheck, QEMU image inventory, Unix permissions, Apache, nginx, Jekyll, process monitoring | Two idle images inspected; two active images skipped; static site and blog reachable |
| [04 — Identity, PAM and logging](04-identity-pam-and-logging/README.md) | Users and groups, SGID, Python CGI, PAM, account lockout and journalctl | Form saved a test response; temporary lockout and password rejection observed |
| [05 — Boot, networking and Incus management](05-boot-network-and-incus-management/README.md) | systemd, kernel/initrd/udev, cgroups, I/O accounting, layered networking, client TLS, image lifecycle | 12.537 s measured boot; new container created from local private image |

## Technical toolkit

- **[Scripts](scripts/README.md)** — reusable Bash examples derived from the VM inventory and system/network diagnostics.
- **[Configuration examples](config/README.md)** — anonymized SSH, Netplan/Open vSwitch, Incus profile, nginx and Incus UI examples.
- **[Troubleshooting journal](troubleshooting.md)** — failure symptoms, investigation, resolution and verification across all five stages.

## Skills demonstrated

| Domain | Topics |
| --- | --- |
| Networks | IPv4/IPv6, routing, DNS, RA, VLAN concepts, Open vSwitch, bridges, forwarding |
| Virtualization | KVM/QEMU, Incus, non-privileged container UID mapping, local reference images, instance lifecycle |
| Linux administration | Debian packages, Bash, permissions, users/groups, Apache2, nginx, systemd, udev |
| Security fundamentals | SSH key authentication, scoped tunnels, least privilege, PAM, log analysis, certificate-based Incus access |
| Diagnostics | ShellCheck, process inspection, JSON, journalctl, cgroups, boot analysis, socket and forwarding database inspection |

## Evidence and scope

The results are drawn from the five original coursework reports. Their numerical measurements and brief output excerpts are preserved where useful, with infrastructure identifiers removed. Screenshot filenames were mentioned in the supplied text, but image files were not provided; no screenshot or live service is fabricated.

The example configurations and scripts are portfolio adaptations, not the original complete lab files. Scripts have local syntax and mock-based checks where documented; they have not been independently executed on the original university infrastructure. All exercises were carried out in an academic lab, not a production environment.

No raw assignment sheets, credentials, full university infrastructure configuration, certificate material, user network addresses, log exports or virtual disk images are published. Work only in a system or lab you are authorized to administer.

---

**FR —** Cinq travaux pratiques d'administration GNU/Linux : virtualisation KVM, réseau IPv4/IPv6 et Open vSwitch, conteneurs Incus, services web, gestion des identités et des journaux, systemd et analyse des ressources. Les résultats, incidents et limites sont documentés dans chaque étape.
