#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR=""
BACKUP_DIR="./backups"
LOG_FILE="./logs/backup_health.log"
RETENTION_DAYS="7"
SERVICES="cron,systemd-resolved,cups"

usage() {
  cat <<'USAGE'
Usage: ./backup_health.sh --source <dir> [options]

Automated backup, retention cleanup, and system health check CLI.

Options:
  --source <dir>           Directory to back up (required)
  --backup-dir <dir>       Backup destination (default: "./backups")
  --log <file>             Log file path (default: "./logs/backup_health.log")
  --retention-days <days>  Delete backups older than N days (default: 7)
  --services <list>        Comma-separated services (default: "cron,systemd-resolved,cups")
  -h, --help               Show this help message and exit
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source) [[ $# -lt 2 ]] && { echo "Error: --source requires a path." >&2; exit 1; }; SOURCE_DIR="$2"; shift 2 ;;
    --backup-dir) [[ $# -lt 2 ]] && { echo "Error: --backup-dir requires a path." >&2; exit 1; }; BACKUP_DIR="$2"; shift 2 ;;
    --log) [[ $# -lt 2 ]] && { echo "Error: --log requires a file path." >&2; exit 1; }; LOG_FILE="$2"; shift 2 ;;
    --retention-days) [[ $# -lt 2 ]] && { echo "Error: --retention-days requires a number." >&2; exit 1; }; RETENTION_DAYS="$2"; shift 2 ;;
    --services) [[ $# -lt 2 ]] && { echo "Error: --services requires a list." >&2; exit 1; }; SERVICES="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Error: unknown option '$1'." >&2; usage >&2; exit 1 ;;
  esac
done

[[ "$SOURCE_DIR" != "/" ]] && SOURCE_DIR="${SOURCE_DIR%/}"
BACKUP_DIR="${BACKUP_DIR%/}"

if [[ -z "$SOURCE_DIR" ]]; then echo "Error: --source is required." >&2; usage >&2; exit 1; fi
if [[ ! -d "$SOURCE_DIR" ]]; then echo "Error: source directory not found: $SOURCE_DIR" >&2; exit 1; fi
if [[ ! "$RETENTION_DAYS" =~ ^[0-9]+$ ]]; then echo "Error: --retention-days must be a non-negative integer." >&2; exit 1; fi

mkdir -p "$BACKUP_DIR" "$(dirname "$LOG_FILE")"

log() {
  local line="[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] $1"
  echo "$line"
  echo "$line" >> "$LOG_FILE"
}

STAMP="$(date -u '+%Y%m%dT%H%M%SZ')"
ARCHIVE_NAME="backup_${STAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

log "START source=$SOURCE_DIR retention=${RETENTION_DAYS}d"

tar -czf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
ENTRY_COUNT="$(tar -tzf "$ARCHIVE_PATH" | wc -l | tr -d ' ')"
log "BACKUP created=$ARCHIVE_PATH entries=$ENTRY_COUNT"

(
  cd "$BACKUP_DIR"
  sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256"
  sha256sum -c "${ARCHIVE_NAME}.sha256" >/dev/null
)
log "VERIFY sha256=OK file=${ARCHIVE_PATH}.sha256"

OLD_FILES="$(find "$BACKUP_DIR" -maxdepth 1 -type f \( -name 'backup_*.tar.gz' -o -name 'backup_*.tar.gz.sha256' \) -mtime +"$RETENTION_DAYS" | sort)"
if [[ -n "$OLD_FILES" ]]; then
  while IFS= read -r old_file; do
    rm -f "$old_file"
    log "RETENTION deleted=$old_file"
  done <<< "$OLD_FILES"
else
  log "RETENTION deleted=0"
fi

DISK_STATUS="$(df -h / | awk 'NR==2 {print $5 " used (" $4 " avail)"}')"
PROC_COUNT="$(($(ps -ef | wc -l) - 1))"
TCP_LISTEN="$(ss -lnt | awk 'NR>1 {c++} END {print c+0}')"

log "HEALTH disk(/)=$DISK_STATUS"
log "HEALTH processes=$PROC_COUNT listening_tcp=$TCP_LISTEN"

IFS=',' read -r -a SVC_LIST <<< "$SERVICES"
for svc in "${SVC_LIST[@]}"; do
  svc="${svc// /}"
  [[ -z "$svc" ]] && continue
  state="$(systemctl is-active "$svc" 2>/dev/null || true)"
  [[ -z "$state" ]] && state="unknown"
  log "HEALTH service=$svc state=$state"
done

log "DONE status=OK log=$LOG_FILE"
