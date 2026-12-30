# 03 — Processes, permissions and web services (TP3)

## 1. Bash and script debugging

Practiced history navigation, Bash options, aliases, shell customization and configuration backup. Installed and configured Oh My Bash as part of the exercise; the public portfolio does not include third-party installer commands or full shell configuration.

Analyzed a Bash QEMU image inventory script with Bash tracing and ShellCheck.

| Problem | Correction |
| --- | --- |
| Inline comment on the shebang prevented execution | Put the comment on a separate line |
| PID-only `pgrep` results did not contain QEMU image arguments | Inspect full process command lines |
| Running VM disk could not be inspected because of a lock | Skip detected active images; do not force shared access |
| Whitespace-sensitive filename iteration | NUL-delimited paths, Bash arrays, quoted variables |
| JSON aggregation could break | Parse and combine data with jq, including an empty array |
| ShellCheck unavailable and no sudo | Downloaded the distribution package and extracted it into a user-owned directory |

The report records successful `bash -n` and ShellCheck validation of the original script. Four images were encountered: two idle images analyzed, two active VM images skipped. Two running QEMU guests and their TAP interfaces were identified.

See [adapted image inventory script](../scripts/inspect-qemu-images.sh). Only excerpts of the coursework script were supplied; the example is a new, conservative adaptation, not a claim that the original complete script has been recovered.

## 2. Apache2 and Unix permissions

Inspected SUID on the password utility and the sticky bit on a shared temporary directory. Changed the interactive umask from 0002 to 0027 and verified a newly created file had mode 0640.

Built a static Apache site with a document root accessible to the developer and readable by the web-service group.

| Object | Lab mode | Reason |
| --- | --- | --- |
| Site directory | 2750 | SGID group inheritance; developer writes, web-service group traverses and reads |
| Static page | 0640 | Developer writes; web-service group reads; no access for others |

Enabled a separate virtual host and validated its configuration with `apache2ctl configtest`. The first request still returned the default page because Apache had not reloaded the new configuration. After reload, an HTTP request returned the new HTML.

## 3. Jekyll and nginx reverse proxy

Created a Debian 12 Incus container, installed SSH, nginx, Ruby and Jekyll, and used key authentication and local port forwarding to access the blog.

```mermaid
flowchart LR
    B["Browser<br/>127.0.0.1:8000"] --> T["SSH tunnel"]
    T --> N["nginx · TCP 80"]
    N --> J["Jekyll · 127.0.0.1:4000"]
```

A missing-Gemfile error was caused by starting Jekyll from the wrong working directory. Running Bundler from the actual blog directory fixed it. The generated default blog was displayed from the client through the proxy and SSH tunnel.

The original nginx listener was dual-stack in the lab. The [example configuration](../config/nginx-jekyll.example.conf) deliberately binds only to loopback for tunnel-based access.

## 4. Processes and resource monitoring

Used `ps`, `pgrep`, `htop`, `uptime`, `free -h` and `nproc` on the Debian VM. Jekyll's process appeared under a high mapped UID on the host because the container was unprivileged.

Selected measurements from the second VM observation:

| Metric | Observed |
| --- | ---: |
| Logical CPUs | 8 |
| Memory total | 3.76 GiB |
| Memory used | 1.11 GiB |
| Load averages (1 / 5 / 15 minutes) | 0.18 / 0.13 / 0.14 |
| Swap | 0 |

Jekyll did not indicate resource saturation in these observations. Unneeded containers were stopped; only the blog container was left running during that test. This was a low-load lab snapshot, not a capacity benchmark.
