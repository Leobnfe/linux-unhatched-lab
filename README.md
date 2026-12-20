# Linux Unhatched Lab

Technical documentation of Linux command-line fundamentals practiced through the NDG Linux Unhatched course (Cisco Networking Academy), covering navigation, permissions, file management, text filtering, networking, processes, package management, I/O redirection, and the `vi` text editor.

**Author:** Leonardo Garcia

## Documented implementations

| Module | Implementation | Applied skills |
| :--- | :--- | :--- |
| Module 01 | [CLI, paths, and directory listing](01-navigation-and-listing/README.md) | Command syntax, case sensitivity, combined options, `pwd`, `cd`, absolute and relative paths, shortcuts (`/`, `~`, `..`, `.`), and `ls -l` sorting (`-t`, `-S`, `-r`) |

## Skills demonstrated

- Command-line navigation using absolute and relative paths in a Linux filesystem.
- Application of standard command syntax (`command [options] [arguments]`), case sensitivity, and combined flags.
- Directory traversal using filesystem shortcuts (`/`, `~`, `..`, `.`).
- Detailed file inspection with `ls -l`, including file types, permissions layout, ownership, timestamps, and sizes.
- Directory sorting by modification time (`-t`), file size (`-S`), and reverse order (`-r`) on `/var/log`.
- Structured technical documentation and command evidence indexing.

## Implementation roadmap

This roadmap covers the Linux fundamentals aligned with the NDG Linux Unhatched curriculum and selected LPI Linux Essentials (010-160) objectives. Items marked as `Planned` represent upcoming study modules rather than demonstrated skills. Documentation will be published progressively as each module is completed and validated in the lab environment.

<details>
<summary>View technical roadmap</summary>

| Module | Implementation | Technical skills | Status |
| :--- | :--- | :--- | :--- |
| Module 01 | CLI, paths, and directory listing | Command syntax, `pwd`, `cd`, absolute/relative paths, shortcuts, `ls -l`, `-t`, `-S`, `-r` | Done |
| Module 02 | Administrative access, permissions, and file management | `su`, `sudo`, symbolic `chmod`, `chown`, `cat`, `head`, `tail`, `cp`, `dd`, `mv`, `rm` | Planned |
| Module 03 | Text filtering, networking, processes, packages, and passwords | `grep`, basic regex, `shutdown`, `date`, `ifconfig`, `ping`, `ps -ef`, `apt-get`, `passwd` | Planned |
| Module 04 | I/O redirection, `vi` editor, and shell scripting | `STDIN`/`STDOUT`/`STDERR`, `>`, `>>`, `echo`, `vi`/`vim` modes, `sys_check.sh` | Planned |

</details>

**Status:** Done = completed and documented; Planned = future implementation.

## Repository organization

Modules are organized sequentially. Each module contains its own documentation covering objectives, architecture or filesystem overview, environment configuration, implementation steps, evidence, results, and conclusions, alongside a separate evidence index and cropped terminal screenshots.

```text
linux-unhatched-lab/
├── README.md
└── 01-navigation-and-listing/
    ├── README.md
    ├── Evidence-index.md
    └── screenshots/
```

## Context

The exercises documented in this repository follow the NDG Linux Unhatched curriculum (Cisco Networking Academy) as supplementary hands-on practice alongside the AWS re/Start program at Escola da Nuvem. Lab commands and screenshots are executed in an isolated Ubuntu VirtualBox VM (`leo-garcia@kernel`) reproducing the course environment, representing controlled training practice rather than production workloads.

This repository will expand progressively as new modules are completed and validated. Only modules with published documentation and captured terminal evidence are linked in the documented implementations section.

