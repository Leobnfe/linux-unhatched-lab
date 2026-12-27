# Project 02 — Read-Only Log Audit & Diagnostic Snapshot CLI

## 1. Objective

Build a reusable, read-only Bash CLI tool (`log_audit.sh`) that parses an authentication/application log file, ranks failed access attempts, and captures a timestamped system diagnostic snapshot before any troubleshooting changes are made.

The goal is to preserve baseline evidence (service logs, disk, memory, and listening sockets) with UTC and local timestamps so operators can compare system state before and after a remediation.

---

## 2. Environment & Scope

| Item | Value |
| :--- | :--- |
| Host / VM | Ubuntu Linux (`lgarcia@kernel`) |
| Shell | Bash (`#!/usr/bin/env bash`, `set -euo pipefail`) |
| Working Directory | `~/labs/02-log-audit-cli` |
| Core Utilities | `journalctl`, `ss`, `free`, `df`, `awk`, `grep`, `sort`, `uniq`, `wc`, `date` |
| Access Mode | Read-only inspection (no `sudo` required for synthetic logs or group `adm` access) |
| Sample Data | `sample_auth.log` (12 synthetic entries using RFC 5737 documentation IPs) |

---

## 3. Workflow Diagram

```mermaid
flowchart TD
    A["CLI Invocation: ./log_audit.sh"] --> B{"Parse Flags<br/>--log, --since, --out, --help"}
    B -->|"-h / --help"| C["Print usage & exit 0"]
    B -->|"Invalid flag or missing/unreadable log"| D["Write error to STDERR & exit 1"]
    B -->|"Valid inputs"| E["Log Analysis<br/>wc -l & grep -c (ERROR, WARN, FAILED)"]
    E --> F["Rank Top Source IPs & Target Users<br/>grep | awk | sort | uniq -c | sort -nr"]
    F --> G["System Diagnostic Snapshot<br/>df -h | free -h | ss -lnt | journalctl --since"]
    G --> H["Save Timestamped Report<br/>reports/audit_&lt;UTC&gt;.txt"]
```

---

## 4. Implementation Overview

- **CLI Flags:**
  - `--log <file>` — path to the target log file *(required)*.
  - `--since <window>` — time window forwarded to `journalctl --since` *(default: `"1 hour ago"`)*.
  - `--out <dir>` — destination folder for generated reports *(default: `"./reports"`)*.
  - `-h`, `--help` — prints usage instructions and exits `0`.
- **Safe Error Handling:** uses `set -euo pipefail` and validates missing arguments, nonexistent files, and unreadable paths before creating any report. Each `grep -c` call appends `|| true` so a zero-match severity does not abort the script prematurely (since `grep -c` exits with status `1` when no lines match).
- **Synthetic Log Hygiene:** testing relies on `sample_auth.log` populated exclusively with reserved documentation IP ranges (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`) to keep repository evidence reproducible without exposing real `/var/log/auth.log` records.

---

## 5. Reproduction & Usage

```bash
# Make the script executable (if needed after downloading) and check syntax
chmod u+x log_audit.sh
bash -n log_audit.sh && echo "Syntax OK"

# Display CLI usage
./log_audit.sh --help

# Negative test: verify controlled failure for a missing log file
./log_audit.sh --log missing.log; echo "exit=$?"

# Run audit and capture diagnostic snapshot
./log_audit.sh --log sample_auth.log --since "1 hour ago"

# Inspect generated report
ls -la reports/
cat reports/audit_*.txt
```

---

## 6. Validation & Evidence

### Verified Snapshot Summary (`audit_20261227T020610Z.txt`)

- **Timestamps:** `2026-12-27 02:06:10 UTC` / `2026-12-26 23:06:10 -03` (`up 11 minutes`, host `kernel`, operator `lgarcia`).
- **Log Severity Counts (`sample_auth.log`):** `Total lines: 12` | `ERROR: 2` | `WARN: 2` | `FAILED: 6`.
- **Top Source IPs (`FAILED`):** `203.0.113.25` (4), `198.51.100.14` (1), `192.0.2.88` (1).
- **Top Target Users (`FAILED`):** `root` (2), `admin` (2), `svc_backup` (1), `guest` (1).
- **Disk Usage (`df -h`):** `/dev/sda2` mounted on `/` at `30%` (`11G` used / `40G` total, `27G` available).
- **Memory Usage (`free -h`):** `2,1Gi` used / `12Gi` total (`10Gi` available); Swap `0B` / `4,0Gi`.
- **Listening Sockets (`ss -lnt`):** loopback-only listeners (`127.0.0.53%lo:53`, `127.0.0.1:631`, `127.0.0.54:53`, `[::1]:631`).
- **Journal Warnings (`journalctl --since "1 hour ago" -p warning --no-pager`):** full output preserved inside the report file (routine VM/desktop boot warnings only).

### Screenshots

1. **Workspace, permissions, syntax check, and synthetic log sample**
   ![Workspace and sample log](screenshots/01-workspace-and-sample-log.png)

2. **CLI help, error handling (`exit=1`), and report generation**
   ![CLI usage and audit run](screenshots/02-cli-usage-and-audit.png)

3. **Generated audit report and system snapshot (sections 1–6 + journal start)**
   ![Audit report summary](screenshots/03-audit-report-summary.png)

<details>
  <summary>View full journalctl output captured in the report</summary>

  ![Full journalctl output](screenshots/04-audit-report-journal-full.png)
</details>

---

## 7. Security Notes & Next Steps

- **Read-Only Posture:** the tool performs no package installation, service restarts, or configuration changes; it strictly reads input logs and system status commands.
- **Data Privacy:** the VM's real `/var/log/auth.log` is excluded from this repository. The `journalctl` excerpt includes only non-sensitive local VM boot messages (including an earlier boot hostname `ghost` and private IPv6 DNS reference `fd17:625c:f037:2::3`).
- **Scope Limitations:** log field parsing expects standard `sshd`-style `for [invalid user] <user> from <ip>` patterns; different log formats require adjusted `awk` expressions.
- **Potential Next Steps:** add `--format json|csv` output, compare two saved snapshots using `diff`, and test scheduled read-only execution against dedicated non-sensitive service logs.
