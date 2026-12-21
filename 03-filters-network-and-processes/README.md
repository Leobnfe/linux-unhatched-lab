# Linux CLI — Text Filtering, Processes, Networking, and Packages

Hands-on practice covering log inspection, basic regular expression filtering with `grep`, read-only process inspection, basic network diagnostics, and package metadata queries on Ubuntu via CLI.

**Author:** Leonardo Garcia  
**Training:** NDG Linux Unhatched (Cisco Networking Academy) — complementary practice for AWS re/Start (Escola da Nuvem)  
**Date:** December 21, 2026  
**Environment:** Local Ubuntu Linux VM (`VirtualBox`, `lgarcia@kernel`)  
**LPI 010-160 alignment:** Objectives 3.2, 4.3, and 4.4  

## 1. Objective

Validate read-only diagnostic and text-processing operations commonly used to troubleshoot Linux servers without a graphical interface: viewing full and partial log files (`cat`, `head`, `tail`), filtering lines with `grep` and basic regular expressions, inspecting active processes (`ps`), checking local interfaces and ICMP reachability (`ip`, `ping`), and querying Debian/Ubuntu package metadata (`apt-cache`).

## 2. Filesystem Overview

```mermaid
flowchart TD
    root["/"] --> home["/home"]
    home --> user["/home/lgarcia (~)"]
    user --> lab03["lab-03"]
    lab03 --> log["servidor.log"]
    user -.-> sys["System inspection (read-only)"]
    sys --> proc["ps -ef"]
    sys --> net["ip -brief addr / ping"]
    sys --> pkg["apt-cache show"]
```

The diagram summarizes the isolated lab directory created under `/home/lgarcia` (`~`) to store the sample log file (`~/lab-03/servidor.log`) alongside the read-only system inspection commands executed for processes, networking, and package metadata.

## 3. Environment Configuration

| Setting | Configuration |
| :--- | :--- |
| Operating system | Ubuntu Linux 26.04.1 LTS (VirtualBox local VM) |
| Hostname | `kernel` |
| Lab user | `lgarcia` |
| Home directory | `/home/lgarcia` (`~`) |
| Target lab directory | `~/lab-03` |
| Interface | Command-line interface (CLI / Bash) |
| Core commands practiced | `cat`, `head`, `tail`, `grep`, `ps`, `ip`, `ping`, `apt-cache` |
| Pre-capture preparation | Created `~/lab-03/servidor.log` via heredoc and ran `clear` so captures show only inspection commands (no `sudo` required) |

## 4. Implementation and Evidence

> All terminal screenshots were captured directly from the isolated local Ubuntu VM reproducing the NDG Linux Unhatched exercises. See the [evidence index](Evidence-index.md) for capture details. No personal public IP addresses, account IDs, or credentials appear in the captures (only internal VirtualBox NAT addresses and Google's public DNS `8.8.8.8`).

### 4.1. Log inspection and pattern filtering (`cat`, `head`, `tail`, `grep`)

I created `~/lab-03` and populated `servidor.log` with six synthetic log entries containing `INFO`, `WARN`, and `ERROR` events. After clearing the terminal, I inspected the full file with `cat`, sliced the first and last two lines with `head -n 2` and `tail -n 2`, listed error lines with line numbers via `grep -n`, and applied two basic regular expressions: a bracket expression anchored to the end of the line (`db0[1-3]$`) and a start-of-line wildcard match (`^2026.*user=`).

```bash
mkdir -p ~/lab-03 && cd ~/lab-03
cat << 'EOF' > servidor.log
2026-12-21 09:00:01 INFO  Servico sshd iniciado na porta 22
2026-12-21 09:04:12 WARN  Tentativa de login invalida user=admin
2026-12-21 09:05:30 INFO  Conexao aceita user=lgarcia ip=10.0.0.15
2026-12-21 09:12:44 ERROR Timeout ao conectar no banco db01
2026-12-21 09:15:02 INFO  Backup finalizado status=OK
2026-12-21 09:18:19 ERROR Falha de permissao em /var/log/app.log
EOF

cat servidor.log
head -n 2 servidor.log
tail -n 2 servidor.log
grep -n "ERROR" servidor.log
grep "db0[1-3]$" servidor.log
grep "^2026.*user=" servidor.log
```

<details>
<summary>View log filtering evidence</summary>

![Log inspection and regex filtering with cat, head, tail, and grep](screenshots/01-filters-head-tail-grep.png)

</details>

### 4.2. Processes, networking, and package queries

Still inside `~/lab-03` and without elevated privileges, I piped `ps -ef` into `head -n 6` to inspect the earliest system processes, checked interface states and addresses with `ip -brief addr`, tested external ICMP connectivity with `ping -c 2 8.8.8.8`, and queried metadata for the `bash` package using `apt-cache show bash | head -n 6`.

```bash
ps -ef | head -n 6
ip -brief addr
ping -c 2 8.8.8.8
apt-cache show bash | head -n 6
```

<details>
<summary>View processes, networking, and packages evidence</summary>

![Read-only process, network, and package queries](screenshots/02-processes-network-and-packages.png)

</details>

## 5. Key Reference

| Command / Pattern | Behavior | Example |
| :--- | :--- | :--- |
| `cat` | Prints the complete contents of a file to standard output | `cat servidor.log` |
| `head -n` | Displays the first `n` lines of a file or piped output | `head -n 2 servidor.log` |
| `tail -n` | Displays the last `n` lines of a file | `tail -n 2 servidor.log` |
| `grep -n` | Filters lines matching a pattern and prints line numbers | `grep -n "ERROR" servidor.log` |
| `ps -ef` | Lists all running processes in full format (`UID`, `PID`, `PPID`, `CMD`) | `ps -ef \| head -n 6` |
| `ip -brief addr` | Shows network interfaces, link state, and assigned IP addresses concisely | `ip -brief addr` |
| `ping -c` | Sends a fixed count of ICMP echo requests to test reachability | `ping -c 2 8.8.8.8` |
| `apt-cache show` | Displays local package cache metadata without modifying the system | `apt-cache show bash \| head -n 6` |

**Basic regex tokens (`grep`):** `^` start of line | `$` end of line | `.` any single character | `*` zero or more of the previous token | `[1-3]` character range/set.

**Core `ps -ef` columns:** `UID` process owner | `PID` process ID | `PPID` parent process ID | `STIME` start time | `TIME` cumulative CPU time | `CMD` command line.

**Least-privilege package flow:** Querying package metadata (`apt-cache show`) runs as a regular user; state-changing actions (`apt-get update`, `apt-get install`) require scoped `sudo`.

## 6. Cloud / AWS Context

Troubleshooting Amazon EC2 Linux instances relies on combining these read-only commands over SSH without modifying system state prematurely. Piping or filtering application and system logs with `tail` and `grep` isolates failing events quickly, `ps -ef` verifies whether a target daemon is running and traces its parent process, `ip -brief addr` and `ping` provide first-pass interface and connectivity checks, and `apt-cache show` inspects package details on Ubuntu/Debian instances before escalating with `sudo` to install or upgrade software.

## 7. Results and Conclusions

- `head -n 2` and `tail -n 2` isolated the first two (`09:00:01` `INFO`, `09:04:12` `WARN`) and last two (`09:15:02` `INFO`, `09:18:19` `ERROR`) entries of `servidor.log`.
- `grep -n "ERROR"` matched lines `4` (`db01` timeout) and `6` (`/var/log/app.log` permission failure); `grep "db0[1-3]$"` matched only the `db01` line, and `grep "^2026.*user="` returned both `user=admin` and `user=lgarcia`.
- `ps -ef | head -n 6` displayed the initial root-owned processes from `PID 1` (`systemd`) through `PID 5` (`[kworker/R-sync_wq]`).
- `ip -brief addr` confirmed `lo` (`127.0.0.1/8`, `::1/128`) and active NAT interface `enp0s3` (`10.0.2.15/24`, plus virtual IPv6 addresses), while `ping -c 2 8.8.8.8` succeeded with `0% packet loss` and `7.590 ms` average RTT (`6.153/7.590/9.028/1.437 ms`).
- `apt-cache show bash | head -n 6` confirmed `bash` package metadata (`Priority: required`, `Section: shells`, `Installed-Size: 2020`, `Architecture: amd64`) without requiring `sudo`.
