# Project 03 — Automated Backup & System Health CLI

## 1. Objective

Build a reusable Bash CLI tool (`backup_health.sh`) that packages a target directory into a timestamped `.tar.gz` archive, verifies integrity with SHA-256 checksums, enforces retention cleanup, runs baseline system health checks, and appends timestamped execution logs.

All tests are executed in an isolated lab folder using synthetic sample files so no production or personal data is exposed.

---

## 2. Environment & Scope

| Item | Value |
| :--- | :--- |
| Host / VM | Ubuntu Linux (`lgarcia@kernel`) |
| Shell | Bash (`#!/usr/bin/env bash`, `set -euo pipefail`) |
| Working Directory | `~/labs/03-backup-health-cli` |
| Core Utilities | `tar`, `gzip`, `find`, `ps`, `df`, `systemctl`, `ss`, `sha256sum`, `awk`, `wc`, `date` |
| Target Services | `cron`, `systemd-resolved`, `cups` |
| Sample Data | `sample_data/` (`app.conf`, `notes.txt` — synthetic files only) |

---

## 3. Workflow Diagram

```mermaid
flowchart TD
    A["CLI Invocation: ./backup_health.sh"] --> B{"Parse & Validate Flags<br/>--source, --retention-days, --services, --help"}
    B -->|"-h / --help"| C["Print usage & exit 0"]
    B -->|"Invalid option / missing directory"| D["Write error to STDERR & exit 1"]
    B -->|"Valid inputs"| E["Create Compressed Archive<br/>tar -czf backup_&lt;UTC&gt;.tar.gz"]
    E --> F["Verify Contents & Integrity<br/>tar -tzf | sha256sum -c"]
    F --> G["Retention Cleanup<br/>find -mtime +N & remove expired pairs"]
    G --> H["System Health Checks<br/>df -h / | ps -ef | ss -lnt | systemctl is-active"]
    H --> I["Append UTC Execution Log<br/>logs/backup_health.log (&gt;&gt;)"]
```

---

## 4. Implementation Overview

- **CLI Flags:**
  - `--source <dir>` — directory to back up *(required)*.
  - `--backup-dir <dir>` — destination folder for `.tar.gz` and `.sha256` files *(default: `"./backups"`)*.
  - `--log <file>` — log file path for timestamped entries *(default: `"./logs/backup_health.log"`)*.
  - `--retention-days <days>` — removes matching backup/checksum files older than `N` days *(default: `7`)*.
  - `--services <list>` — comma-separated systemd services checked with `systemctl is-active` *(default: `"cron,systemd-resolved,cups"`)*.
  - `-h`, `--help` — displays usage instructions and exits `0`.
- **Integrity Verification:** creates a `.sha256` sidecar file next to each archive and validates it immediately with `sha256sum -c`, alongside listing entries via `tar -tzf`.
- **Safe Retention Cleanup:** restricts `find` to `-maxdepth 1` and matching filenames (`backup_*.tar.gz` and `backup_*.tar.gz.sha256`) older than `+$RETENTION_DAYS` days so unrelated files in the directory are never touched.
- **Persistent Logging:** uses a helper function that prints each UTC-timestamped line to `STDOUT` and appends it to the log file with `>>`.

---

## 5. Reproduction & Usage

```bash
# Check permissions, sample files, syntax, and CLI help
ls -la
ls -la sample_data/
bash -n backup_health.sh && echo "Syntax OK"
./backup_health.sh --help

# Simulate expired backup files (10 days old) and run with 7-day retention
mkdir -p backups
touch -d "10 days ago" backups/backup_old_test.tar.gz backups/backup_old_test.tar.gz.sha256
./backup_health.sh --source ./sample_data --retention-days 7

# Verify generated archive contents and SHA-256 checksum
LATEST="$(ls -t backups/backup_*.tar.gz | head -n 1)"
tar -tzf "$LATEST"
(cd backups && sha256sum -c "$(basename "$LATEST").sha256")

# Inspect timestamped log and host baseline
cat logs/backup_health.log
df -h /
ps -ef | head -n 6
```

---

## 6. Validation & Evidence

### Verified Run Summary (`2026-12-27T02:49:45Z`)

- **Workspace & Syntax:** `backup_health.sh` (`3586` bytes, `-rwxrw-r--`), `sample_data/app.conf` (`48` bytes), `sample_data/notes.txt` (`80` bytes), `bash -n` returned `Syntax OK`.
- **Archive & Checksum:** created `backup_20261227T024945Z.tar.gz` (`301` bytes, `3` entries: `sample_data/`, `sample_data/notes.txt`, `sample_data/app.conf`) and `backup_20261227T024945Z.tar.gz.sha256` (`97` bytes); `sha256sum -c` returned `OK`.
- **Retention Cleanup:** expired test pair (`backup_old_test.tar.gz` and `backup_old_test.tar.gz.sha256`, dated `Dec 16 23:49`) automatically removed under `--retention-days 7`.
- **System Health Snapshot:** `/` (`/dev/sda2`) at `30%` used (`11G` used / `40G` total, `27G` avail), `240` running processes, `4` listening TCP sockets, and `cron`, `systemd-resolved`, and `cups` all `active`.
- **Log Output:** `11` UTC-timestamped entries persisted to `logs/backup_health.log` ending with `DONE status=OK`.

### Screenshots

1. **Workspace, permissions, sample data, syntax check, and CLI help**
   ![Workspace and CLI help](screenshots/01-workspace-and-help.png)

2. **Backup creation, retention cleanup, archive listing, and SHA-256 verification**
   ![Backup retention and verification](screenshots/02-backup-retention-and-verify.png)

3. **Persistent execution log, disk usage, and process baseline**
   ![Health check and log](screenshots/03-health-check-and-log.png)

---

## 7. Security Notes & Next Steps

- **Data Hygiene:** generated `backups/` and `logs/` folders from local lab runs are excluded from this repository; only the script and synthetic `sample_data/` files are committed.
- **Scope Limitations:** service validation checks local systemd unit state (`systemctl is-active`) rather than remote application endpoints, and `find -mtime +N` rounds file age down to full 24-hour periods.
- **Potential Next Steps:** schedule non-interactive runs with `cron` (`crontab -e`), add an optional `--dry-run` flag before retention deletion, and test restoring an archive to a temporary folder (`tar -xzf`).
