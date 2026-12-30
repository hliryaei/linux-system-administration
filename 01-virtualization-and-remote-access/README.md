# 01 — Virtualization and remote access (TP1)

## Objective

Establish access to a remote virtualization environment, validate networking, and provision both a command-line Linux VM and a graphical Linux desktop.

## 1. VPN and dual-stack networking

On macOS, imported the authorized university OpenVPN profile using OpenVPN Connect and inspected network interfaces, IPv4/IPv6 routes, DNS resolvers and name resolution.

| Check | Tool | Observed result |
| --- | --- | --- |
| Tunnel addresses | `ifconfig` | IPv4 and IPv6 tunnel addresses present |
| IPv4 routes | `netstat -rn -f inet` | Routes to lab networks used the VPN interface |
| IPv6 routes | `netstat -rn -f inet6` | Infrastructure prefix routed via VPN |
| Resolver configuration | `scutil --dns` | IPv4 and IPv6 DNS servers available |
| Internal hostname | `host` | Both A and AAAA responses retrieved |

The original report included exact lab network addresses and tunnel details; they are intentionally omitted.

## 2. SSH authentication

Generated a dedicated ED25519 key pair, configured a client alias with an explicit identity and validated key-based login to the hypervisor. The private key stayed on the client. A separate VS Code Remote SSH connection was also used.

Representative example for an authorized lab (replace placeholders):

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_lab -C lab-access
ssh-copy-id -i ~/.ssh/id_ed25519_lab.pub lab-hypervisor
ssh -o BatchMode=yes -o PreferredAuthentications=publickey lab-hypervisor
```

Verify server host-key fingerprints through a trusted channel before enrolling a key. Never publish the private key.

## 3. KVM virtual machines

Prepared a working directory and linked the laboratory's provided images/scripts. Declared VMs using the institution's YAML wrapper around KVM and QEMU.

| VM | Image | RAM | Role |
| --- | --- | --- | --- |
| Debian | Debian testing, QCOW2 | 2 GiB | Command-line VM |
| Ubuntu Desktop | Ubuntu Desktop, QCOW2 | 4 GiB | Graphical VM |

Both VMs were reported running and automatically received IPv4/IPv6 addresses on the assigned virtual access network. Debian was first reached through an IPv6 link-local address and interface scope on the hypervisor, then directly from macOS using its assigned global IPv6 address and VS Code Remote SSH.

Validation in the VM: `whoami`, `hostname` and `pwd` returned the expected guest identity. The real TAP numbers, account names and VM addresses are not included.

## 4. SPICE graphical access

The Ubuntu VM's SPICE listener was bound to IPv6 loopback on the hypervisor. A tunnel targeting IPv4 loopback initially failed with `Connection refused`. Inspecting the listener with `ss -ltn` revealed the mismatch.

The corrected connection chain was:

```mermaid
flowchart LR
    V["Remote Viewer<br/>Local loopback"] --> T["SSH local forwarding"]
    T --> S["Remote IPv6 loopback<br/>SPICE listener"]
    S --> U["Ubuntu Desktop"]
```

Illustrative command: replace the remote SPICE port with the port assigned to your own VM.

```bash
# Example remote port; not the university's actual assigned port.
ssh -N -o ExitOnForwardFailure=yes -L '127.0.0.1:5900:[::1]:5901' lab-hypervisor
```

The desktop was successfully displayed in Remote Viewer after authentication. No SPICE password or password-file paths are published.

## 5. Browser-based desktop access

Installed Chrome Remote Desktop on the Ubuntu VM in the permitted lab exercise. The existing session used Wayland; installed XFCE to provide a separate X11 session. Registered the VM with the user's account and successfully opened the XFCE desktop from a browser.

This was an authorized coursework experiment, not a recommendation to expose production hosts to third-party remote access. No enrollment command, token, PIN or account identifier is included.

## Outcome

The report records all five objectives achieved: VPN checks, SSH key login, Debian KVM provisioning, SPICE through SSH and browser-based remote desktop. The strongest troubleshooting example is the IPv4 versus IPv6 loopback mismatch.
