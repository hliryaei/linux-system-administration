# 04 — Identity, PAM and logging (TP4)

## 1. Local identity and delegated web content

Used `getent passwd`, `id` and `groups` to inspect identities and group membership. Created a local development account and granted the relevant group permissions, rather than giving it general administrative rights.

Created an Apache2 dynamic site with a Python CGI handler. The SGID document root was owned by root and the web-service group, with mode 2770. The development account was a member of that group. A responses file was group-readable/writable (0660) and HTTP access to it was restricted through the virtual-host configuration.

The form was submitted through a local SSH tunnel. The report confirms a test response was written and the HTTP access log recorded a successful POST. The real name and example response are omitted.

The actual form and CGI source were not supplied. This is a documented lab outcome, not a published application. A real application would require input validation, output encoding, authorization, CSRF considerations where applicable, private storage outside the document root and more restrictive separation between writable data and executable code. Group-writable CGI code in the exercise is not a production hardening pattern.

## 2. PAM in a disposable container

Performed PAM experiments inside Incus c1 rather than directly modifying the VM used for other labs.

| Experiment | Observation |
| --- | --- |
| `pam_umask` | Default mask changed from 0002 to 0007; new regular-file mode changed from 0664 to 0660 |
| `pam_faillock` | Three deliberate failed logins caused the test account to become temporarily locked for 10 minutes |
| `pam_pwquality` | A password missing a required uppercase character was rejected; password remained unchanged |
| Password-history configuration | History of five was configured in the report; reuse prevention was not separately demonstrated |

The exercise's password-quality policy specified a minimum length of 12, character-class rules and dictionary/user checks. This describes the assigned experiment, not a modern password-policy recommendation.

PAM is security-critical and configuration depends on the distribution and module stack. Keep a working recovery session, test in a disposable instance, and verify documentation and rollback options before changes. A full PAM stack or broad edit command is intentionally not published.

Read-only checks for the administrator in an authorized test container:

```bash
id
umask
sudo faillock --user lab-test
sudo journalctl --grep 'pam_faillock' --no-pager
```

The lockout scenario used a dedicated test account; no real authentication credentials were disclosed.

## 3. systemd journal and service logs

Checked time synchronization and time zones on the VM and container. The VM reported active NTP and a synchronized clock; the container used its host's clock. Both were set to Europe/Paris for the exercise.

Authorized journal access was granted through group membership. Logs can contain sensitive data; access should be limited to staff who need it.

Representative read-only diagnostic commands:

```bash
timedatectl
journalctl --list-boots
journalctl -k
journalctl -n 20 -u ssh.service --no-pager
journalctl -n 10 -u apache2.service --no-pager
journalctl _COMM=su --grep 'pam_faillock' --no-pager
```

The VM's kernel logs identified KVM. Container kernel log access returned no entries in the observed setup, consistent with the shared kernel and container visibility restrictions.

### Correlation of events

- SSH journal: successful key-based and PAM-authenticated logins observed.
- Apache access log: request to the CGI handler returned HTTP 200; response-file inspection also confirmed a test submission was saved.
- Authentication journal: temporary lockout event and failed su attempt for the dedicated test account were captured.
- Verbose sudo journal: user ID, command and host fields were examined to correlate configuration changes.

Only summarized observations are published; full logs, identifiers and command histories are excluded.
