# Linux CLI — Navigation, Paths, and Directory Listing

Hands-on practice covering Linux command syntax, filesystem navigation with absolute and relative paths, and detailed directory inspection with `ls`.

**Author:** Leonardo Garcia  
**Training:** NDG Linux Unhatched (Cisco Networking Academy) — complementary practice for AWS re/Start (Escola da Nuvem)  
**Date:** December 20, 2026  
**Environment:** Local Ubuntu Linux VM (`VirtualBox`, `leo-garcia@kernel`)  
**LPI 010-160 alignment:** Objectives 2.1 and 2.3  

## 1. Objective

Validate foundational command-line operations required to operate Linux servers without a graphical interface: executing case-sensitive commands with combined options, traversing the directory hierarchy using absolute paths, relative paths, and shortcuts, and interpreting detailed file listings in `/var/log`.

## 2. Filesystem Overview

```mermaid
flowchart TD
    root["/"] --> bin["/bin"]
    root --> boot["/boot"]
    root --> dev["/dev"]
    root --> etc["/etc"]
    root --> home["/home"]
    root --> lib["/lib"]
    root --> media["/media"]
    root --> mnt["/mnt"]
    root --> opt["/opt"]
    root --> var["/var"]
    home --> user["/home/leo-garcia (~)"]
    user --> docs["Documents"]
    docs --> school["School"]
    school --> art["Art"]
    var --> log["/var/log"]
```

The diagram summarizes the standard top-level directories introduced in the course alongside the navigation path reproduced in the lab (`/home/leo-garcia/Documents/School/Art`) and the log directory inspected with `ls` (`/var/log`).

## 3. Environment Configuration

| Setting | Configuration |
| :--- | :--- |
| Operating system | Ubuntu Linux (VirtualBox local VM) |
| Hostname | `kernel` |
| Lab user | `leo-garcia` |
| Home directory | `/home/leo-garcia` (`~`) |
| Target inspection directory | `/var/log` |
| Interface | Command-line interface (CLI / Bash) |
| Core commands practiced | `ls`, `pwd`, `cd`, `head` (output slicing) |
| Optional syntax demonstration | `aptitude moo` (`-v`, `-vv`, `-vvv`) |

## 4. Implementation and Evidence

> All terminal screenshots were captured directly from the isolated local Ubuntu VM reproducing the NDG Linux Unhatched exercises. See the [evidence index](Evidence-index.md) for capture details. No public IP addresses, account IDs, or personal credentials appear in the captures.

### 4.1. Command syntax, case sensitivity, and path navigation

I tested Linux command case sensitivity by running `LS` before executing lowercase commands. I then verified my working directory with `pwd`, navigated to the filesystem root (`/`), returned using an absolute path (`/home/leo-garcia`), descended multiple levels with a relative path (`Documents/School/Art`), moved up two parent levels using `../..`, and returned to the home directory using `~`.

```bash
LS
pwd
cd /
cd /home/leo-garcia
cd Documents/School/Art
pwd
cd ../..
pwd
cd ~
```

<details>
<summary>View navigation and syntax evidence</summary>

![Command syntax, case sensitivity, and path navigation](screenshots/01-case-sensitivity-and-paths.png)

</details>

### 4.2. Long listing and sorting on `/var/log`

I inspected `/var/log` using `ls -lSr` piped to `head -n 30` to display full metadata (`-l`), sort entries by file size (`-S`), reverse the sort order (`-r`) from smallest to largest, and keep the terminal capture readable. The output starts at `total 4500` followed by the first 29 entries (`0` to `4096` bytes), differentiating regular files (`-`), a symbolic link (`l`), and directories (`d`) — including an ACL marker (`+` on `journal`) — alongside link counts, user and group ownership, sizes, timestamps, and names.

```bash
ls -lSr /var/log | head -n 30
```

<details>
<summary>View directory listing and sorting evidence</summary>

![Long listing sorted by ascending file size in /var/log](screenshots/02-long-listing-var-log.png)

</details>

## 5. Key Reference

| Flag / Shortcut | Behavior | Example |
| :--- | :--- | :--- |
| `/` | Filesystem root directory | `cd /` |
| `~` | Current user's home directory | `cd ~` |
| `..` | Parent directory (one level up) | `cd ../..` |
| `.` | Current directory | Reference for local paths |
| `-l` | Long listing format (type, permissions, links, owner, group, size, timestamp, name) | `ls -l /var/log` |
| `-t` | Sort by modification timestamp | `ls -lt /var/log` |
| `-S` | Sort by file size (largest first) | `ls -l -S /var/log` |
| `-r` | Reverse active sort order | `ls -lSr /var/log` |

**File type indicators (1st character of `ls -l`):** `-` regular file | `d` directory | `l` symbolic link (displays `->` target) | `s` socket | `p` pipe | `b` block device | `c` character device.

**Option chaining:** `ls -l -r`, `ls -rl`, and `ls -lr` produce identical output.

## 6. Cloud / AWS Context

Remote administration on Amazon EC2 Linux instances via SSH operates exclusively through the CLI. Confirming the active directory (`pwd`), combining absolute and relative navigation accurately, and triaging log files under `/var/log` by modification time (`ls -lt`) or size (`ls -lSr`) form the baseline workflow prior to checking permissions, services, or networking.

## 7. Results and Conclusions

- `LS` returned `LS: command not found`, confirming command case sensitivity on the Ubuntu environment.
- Absolute (`/home/leo-garcia`) and relative (`Documents/School/Art`, `../..`) paths resolved to the expected locations validated by `pwd`.
- Combining `-lSr` on `/var/log` (piped to `head -n 30`) produced ascending file-size sorting from `0` to `4096` bytes with complete ownership, permission, symlink, and type metadata visible.
