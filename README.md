# Linux Unhatched Lab

Linux command-line fundamentals documented as complementary hands-on practice for **AWS re/Start (Escola da Nuvem)**, aligned with the **NDG Linux Unhatched (Cisco Networking Academy)** curriculum and selected **LPI Linux Essentials (010-160)** objectives.

All exercises are executed and validated in a local Ubuntu virtual machine (`leo-garcia@kernel`) via VirtualBox, replacing the original browser sandbox to mirror realistic server administration workflows.

---

## Lab environment

- **Operating System:** Ubuntu (VirtualBox VM)
- **Host / User:** `leo-garcia@kernel`
- **Primary Focus:** CLI navigation, permissions, file management, text filtering, networking, processes, packages, redirection, `vi`, and practical Bash scripting.

---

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

### Applied personal projects

Beyond the guided course modules, these independent projects apply Linux fundamentals to realistic IT support, troubleshooting, and cloud-aligned operations scenarios. All projects marked as `Planned` will be added progressively under `projects/` once implemented and validated.

<details>
<summary>View personal projects roadmap</summary>

| Project | Implementation | Technical skills | Status |
| :--- | :--- | :--- | :--- |
| Project 01 | Multi-user workspace & least-privilege setup | Users, groups, `chown`, `chmod`, shared directories, authorized vs. denied access validation | Planned |
| Project 02 | Authentication & system log auditor | `grep`, basic regex, pipes, `tail`, `/var/log` parsing, summary report redirection (`>`, `>>`) | Planned |
| Project 03 | Automated backup & system health CLI | Bash scripting, `tar`, disk/process checks (`ps -ef`), service reachability, timestamped logs, retention cleanup | Planned |

</details>

**Status:** Done = completed and documented; Planned = future implementation.

---

## Repository organization

Modules are organized sequentially. Each module contains its own documentation covering objectives, architecture or filesystem overview, environment configuration, implementation steps, evidence, results, and conclusions, alongside a `screenshots/` folder and an `Evidence-index.md` file.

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
└── projects/                        # Added as personal projects are completed
    ├── 01-rbac-workspace/
    ├── 02-log-audit-cli/
    └── 03-backup-and-health-cli/
```

---

## License

This repository is documented for educational and portfolio purposes.
