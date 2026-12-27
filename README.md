# Linux Unhatched Lab

Linux command-line fundamentals documented as complementary hands-on practice for **AWS re/Start (Escola da Nuvem)**, aligned with the **NDG Linux Unhatched (Cisco Networking Academy)** curriculum and selected **LPI Linux Essentials (010-160)** objectives.

All exercises are executed and validated in a local Ubuntu virtual machine (`leo-garcia@kernel` in Module 01; `lgarcia@kernel` in Modules 02–04 and applied projects) via VirtualBox, replacing the original browser sandbox to mirror realistic server administration workflows.

## Documented implementations

| Module | Implementation | Applied skills |
| :--- | :--- | :--- |
| Module 01 | [CLI, paths, and directory listing](01-navigation-and-listing/README.md) | Command syntax, case sensitivity, combined options, `pwd`, `cd`, absolute and relative paths, shortcuts (`/`, `~`, `..`, `.`), and `ls -l` sorting (`-t`, `-S`, `-r`) |
| Module 02 | [Permissions, ownership, and file management](02-permissions-and-crud/README.md) | `sudo`, symbolic and octal `chmod` (`u+x`, `400`), `chown`, `mkdir -p`, `touch`, `cp`, `mv`, `rm`, and `ls -R` |
| Module 03 | [Text filtering, processes, networking, and packages](03-filters-network-and-processes/README.md) | `cat`, `head -n`, `tail -n`, `grep`, basic regex (`^`, `$`, `.*`, `[1-3]`), `ps -ef`, `ip -brief addr`, `ping -c`, and `apt-cache show` |
| Module 04 | [I/O redirection, `vi` editor, and Bash scripting](04-redirection-vi-and-scripting/README.md) | `STDIN`/`STDOUT`/`STDERR`, `<`, `>`, `>>`, `2>`, `echo`, `wc -l`, `vi` modal editing, `chmod u+x`, `sys_check.sh`, `uptime -p`, `df -h /` |

## Lab environment

- **Operating System:** Ubuntu (VirtualBox VM)
- **Host / User:** `leo-garcia@kernel` (Module 01) / `lgarcia@kernel` (Modules 02–04 and applied projects)
- **Primary Focus:** CLI navigation, permissions, RBAC least-privilege workspaces, file management, text filtering, networking, processes, packages, redirection, `vi`, and practical Bash scripting.

## Skills demonstrated

- Command-line navigation using absolute and relative paths in a Linux filesystem.
- Application of standard command syntax (`command [options] [arguments]`), case sensitivity, and combined flags.
- Directory traversal using filesystem shortcuts (`/`, `~`, `..`, `.`).
- Detailed file inspection with `ls -l`, including file types, permissions layout, ownership, timestamps, and sizes.
- Directory sorting by modification time (`-t`), file size (`-S`), and reverse order (`-r`) on `/var/log`.
- Administrative command execution with `sudo` and ownership management (`chown`), verified before and after with `ls -l`.
- File permission management using symbolic (`u+x`) and octal (`400`, `640`, `2750`) modes with `chmod`, including restricting private key permissions for SSH/EC2 usage and applying `setgid` group inheritance.
- Multi-user workspace administration using `groupadd`, `useradd -M -s /usr/sbin/nologin`, `getent group`, `id`, and cross-account access testing (`sudo -u`) to validate authorized vs. denied operations.
- File and directory CRUD operations using `mkdir -p`, `touch`, `cp`, `mv`, and permanent deletion with `rm`, verified recursively with `ls -R`.
- Log inspection and text filtering using `cat`, `head -n`, `tail -n`, and `grep` with basic regular expressions (`^`, `$`, `.*`, `[1-3]`).
- Read-only process inspection (`ps -ef`), basic network diagnostics (`ip -brief addr`, `ping -c`), and package metadata lookup (`apt-cache show`) without elevated privileges.
- Standard stream redirection (`STDIN`, `STDOUT`, `STDERR`) using `<`, `>`, `>>`, and `2>`, tested with `echo`, `wc -l`, and captured `ls` errors.
- Modal file editing in `vi` and creation of an executable Bash system-check script (`sys_check.sh`) combining `#!/bin/bash`, `chmod u+x`, `date`, `whoami`, `hostname`, `uptime -p`, `ps -e --no-headers | wc -l`, and `df -h /`.
- Structured technical documentation and command evidence indexing.

## Implementation roadmap

This roadmap covers the Linux fundamentals aligned with the NDG Linux Unhatched curriculum and selected LPI Linux Essentials (010-160) objectives. Items marked as `Planned` represent upcoming study modules rather than demonstrated skills. Documentation will be published progressively as each module is completed and validated in the lab environment.

<details>
<summary>View technical roadmap</summary>

| Module | Implementation | Technical skills | Status |
| :--- | :--- | :--- | :--- |
| Module 01 | CLI, paths, and directory listing | Command syntax, `pwd`, `cd`, absolute/relative paths, shortcuts, `ls -l`, `-t`, `-S`, `-r` | Done |
| Module 02 | Permissions, ownership, and file management | `sudo`, symbolic and octal `chmod`, `chown`, `mkdir -p`, `touch`, `cp`, `mv`, `rm`, `ls -R` | Done |
| Module 03 | Text filtering, processes, networking, and packages | `cat`, `head -n`, `tail -n`, `grep`, basic regex, `ps -ef`, `ip -brief addr`, `ping -c`, `apt-cache show` | Done |
| Module 04 | I/O redirection, `vi` editor, and Bash scripting | `STDIN`/`STDOUT`/`STDERR`, `<`, `>`, `>>`, `2>`, `echo`, `wc -l`, `vi`, `sys_check.sh`, `uptime -p`, `df -h /` | Done |

</details>

**Status:** Done = completed and documented; Planned = future implementation.

## Applied personal projects

Beyond the guided course modules, these independent projects apply Linux fundamentals to realistic IT support, troubleshooting, and cloud-aligned operations scenarios. All projects marked as `Planned` will be added progressively under `projects/` once implemented and validated.

<details>
<summary>View personal projects roadmap</summary>

| Project | Implementation | Technical skills | Status |
| :--- | :--- | :--- | :--- |
| Project 01 | [Multi-user workspace & least-privilege setup](projects/01-rbac-workspace/README.md) | Users, groups, `chown`, `chmod` (`2750` / `640`), shared directories, authorized vs. denied access validation | Done |
| Project 02 | [Read-only log audit & diagnostic snapshot CLI](projects/02-log-audit-cli/README.md) | Bash CLI, `grep`, `awk`, `sort`, `uniq -c`, `wc -l`, pipes, redirection (`>`), `journalctl --since`, `df -h`, `free -h`, `ss -lnt`, timestamped snapshots | Done |
| Project 03 | [Automated backup & system health CLI](projects/03-backup-health-cli/README.md) | Bash scripting, `tar`, `gzip`, `sha256sum`, `find -mtime`, `df -h`, `ps -ef`, `ss -lnt`, `systemctl is-active`, timestamped logs (`>>`), retention cleanup | Done |

</details>



**Status:** Done = completed and documented; Planned = future implementation.

## Repository organization

Modules are organized sequentially. Each module contains its own documentation covering objectives, architecture or filesystem overview, environment configuration, implementation steps, evidence, results, and conclusions, alongside a `screenshots/` folder (plus an `Evidence-index.md` file in Module 01).

Independent hands-on projects live under `projects/`, separated from the guided course modules.

```text
linux-unhatched-lab/
├── README.md
├── 01-navigation-and-listing/
│   ├── README.md
│   ├── Evidence-index.md
│   └── screenshots/
│       ├── 01-case-sensitivity-and-paths.png
│       └── 02-long-listing-var-log.png
├── 02-permissions-and-crud/
│   ├── README.md
│   └── screenshots/
│       ├── 01-permissions-chmod-chown.png
│       └── 02-crud-files-and-directories.png
├── 03-filters-network-and-processes/
│   ├── README.md
│   └── screenshots/
│       ├── 01-filters-head-tail-grep.png
│       └── 02-processes-network-and-packages.png
├── 04-redirection-vi-and-scripting/
│   ├── README.md
│   └── screenshots/
│       ├── 01-io-redirection-and-streams.png
│       ├── 02-vi-edit-sys-check.png
│       └── 03-sys-check-execution.png
└── projects/
    ├── 01-rbac-workspace/
    │   ├── README.md
    │   └── screenshots/
    │       ├── 01-users-group-and-workspace.png
    │       ├── 02-file-creation-and-permissions.png
    │       └── 03-access-validation-matrix.png
    ├── 02-log-audit-cli/
    │   ├── README.md
    │   ├── log_audit.sh
    │   ├── sample_auth.log
    │   └── screenshots/
    │       ├── 01-workspace-and-sample-log.png
    │       ├── 02-cli-usage-and-audit.png
    │       ├── 03-audit-report-summary.png
    │       └── 04-audit-report-journal-full.png
    └── 03-backup-health-cli/
        ├── README.md
        ├── backup_health.sh
        ├── sample_data/
        │   ├── app.conf
        │   └── notes.txt
        └── screenshots/
            ├── 01-workspace-and-help.png
            ├── 02-backup-retention-and-verify.png
            └── 03-health-check-and-log.png
```

## Context

The exercises documented in this repository follow the NDG Linux Unhatched curriculum (Cisco Networking Academy) as supplementary hands-on practice alongside the AWS re/Start program at Escola da Nuvem. Lab commands and screenshots are executed in an isolated Ubuntu VirtualBox VM (`leo-garcia@kernel` in Module 01; `lgarcia@kernel` in Modules 02–04 and applied projects) reproducing the course environment, representing controlled training practice rather than production workloads.

This repository will expand progressively as new modules and projects are completed and validated. Only modules and projects with published documentation and captured terminal evidence are linked in the documented implementations and project roadmap sections.

## License

This repository is documented for educational and portfolio purposes.
