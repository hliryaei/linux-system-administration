# Troubleshooting journal

A cross-lab summary of incidents documented in the original reports.

| Stage | Symptom | Investigation and resolution | Verification |
| --- | --- | --- | --- |
| TP1 | SPICE tunnel: connection refused | Listener used IPv6 loopback, not IPv4 loopback; corrected remote tunnel destination | Remote graphical desktop visible |
| TP2 | Serial console connected but login prompt missing | Checked serial-getty; temporarily restored previous network configuration and restarted guest | Console returned; bridge applied from console; SSH retested |
| TP2 | Incus client present, server unreachable | Checked running service and authorized group membership; reconnected | Client and server versions returned |
| TP2 | Incus storage pool creation failed | Driver name was supplied as a storage path; used default path | Directory-backed pool created |
| TP3 | Bash script unable to launch | Inline shebang comment interpreted as executable argument; separated comment | Script launched |
| TP3 | QEMU disk inspection failed on active image | PID-only process output hid arguments; inspected full QEMU command lines and skipped active images | Two idle images inspected, two active images skipped; valid JSON |
| TP3 | ShellCheck unavailable without sudo | Bypassed shell alias, downloaded package and extracted locally | ShellCheck reported OK for original script |
| TP3 | New Apache site still showed default page | Configuration was enabled but not reloaded | New HTML returned after reload |
| TP3 | Jekyll could not locate Gemfile | Working directory was the home directory rather than the blog | Blog loaded through nginx/SSH |
| TP4 | Account lockout experiment | Recorded failed authentication attempts using a dedicated account in a disposable container | Temporary lockout and corresponding journal events observed |
| TP5 | Boot tool / socket tool absent | Debian used Dracut; substituted lsinitrd for lsinitramfs and ss for unavailable lsof | Initrd modules and service listeners inspected |
| TP5 | ISO URL returned HTTP 404 | Substituted a local test file in the authorized lab | Apache I/O accounting observed during local HTTP transfer |
| TP5 | Incus UI returned HTTP 404 | Checked installed assets and supplied UI location with systemd drop-in | UI reachable via loopback HTTPS tunnel |
| TP5 | Client forwarding port unavailable | Chose an alternate local port | Browser opened UI on alternate port |

The TP2 network, TP4 PAM and TP5 management changes carry lockout or security risks. The report documents an academic, authorized setting; test reversible changes in isolated instances and maintain recovery access. These summaries intentionally omit private endpoints and exact sensitive configuration.
