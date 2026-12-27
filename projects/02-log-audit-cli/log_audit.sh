#!/usr/bin/env bash
set -euo pipefail

LOG_FILE=""
SINCE="1 hour ago"
OUT_DIR="./reports"

usage() {
  cat <<'USAGE'
Usage: ./log_audit.sh --log <file> [--since <window>] [--out <dir>]

Read-only log audit and system diagnostic snapshot.

Options:
  --log <file>      Path to the log file to audit (required)
  --since <window>  Time window for journalctl (default: "1 hour ago")
  --out <dir>       Output directory for the report (default: "./reports")
  -h, --help        Show this help message and exit
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --log)
      if [[ $# -lt 2 ]]; then
        echo "Error: --log requires a file path." >&2
        exit 1
      fi
      LOG_FILE="$2"
      shift 2
      ;;
    --since)
      if [[ $# -lt 2 ]]; then
        echo "Error: --since requires a time window." >&2
        exit 1
      fi
      SINCE="$2"
      shift 2
      ;;
    --out)
      if [[ $# -lt 2 ]]; then
        echo "Error: --out requires a directory path." >&2
        exit 1
      fi
      OUT_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option '$1'." >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$LOG_FILE" ]]; then
  echo "Error: --log is required." >&2
  usage >&2
  exit 1
fi

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Error: log file not found: $LOG_FILE" >&2
  exit 1
fi

if [[ ! -r "$LOG_FILE" ]]; then
  echo "Error: log file is not readable: $LOG_FILE" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

FILE_STAMP="$(date -u '+%Y%m%dT%H%M%SZ')"
REPORT_FILE="${OUT_DIR%/}/audit_${FILE_STAMP}.txt"

TOTAL_LINES="$(wc -l < "$LOG_FILE" | tr -d ' ')"
ERROR_COUNT="$(grep -c 'ERROR' "$LOG_FILE" || true)"
WARN_COUNT="$(grep -c 'WARN' "$LOG_FILE" || true)"
FAILED_COUNT="$(grep -c 'FAILED' "$LOG_FILE" || true)"

{
  echo "========================================"
  echo "LOG AUDIT & SYSTEM DIAGNOSTIC SNAPSHOT"
  echo "========================================"
  echo "Generated (UTC)  : $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo "Generated (Local): $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "Host             : $(hostname)"
  echo "Operator         : $(whoami)"
  echo "Uptime           : $(uptime -p)"
  echo "Log File         : $LOG_FILE"
  echo "Journal Window   : $SINCE"
  echo
  echo "--- 1. LOG SEVERITY SUMMARY ---"
  echo "Total lines : $TOTAL_LINES"
  echo "ERROR       : $ERROR_COUNT"
  echo "WARN        : $WARN_COUNT"
  echo "FAILED      : $FAILED_COUNT"
  echo
  echo "--- 2. TOP SOURCE IPs (FAILED) ---"
  if [[ "$FAILED_COUNT" -gt 0 ]]; then
    grep 'FAILED' "$LOG_FILE" \
      | awk '{for (i=1; i<=NF; i++) if ($i=="from") { print $(i+1); break }}' \
      | sort | uniq -c | sort -nr
  else
    echo "No FAILED entries found."
  fi
  echo
  echo "--- 3. TOP TARGET USERS (FAILED) ---"
  if [[ "$FAILED_COUNT" -gt 0 ]]; then
    grep 'FAILED' "$LOG_FILE" \
      | awk '{for (i=1; i<=NF; i++) if ($i=="for") { if ($(i+1)=="invalid" && $(i+2)=="user") print $(i+3); else print $(i+1); break }}' \
      | sort | uniq -c | sort -nr
  else
    echo "No FAILED entries found."
  fi
  echo
  echo "--- 4. DISK USAGE (df -h) ---"
  df -h
  echo
  echo "--- 5. MEMORY USAGE (free -h) ---"
  free -h
  echo
  echo "--- 6. LISTENING SOCKETS (ss -lnt) ---"
  ss -lnt
  echo
  echo "--- 7. JOURNAL WARNINGS/ERRORS (journalctl) ---"
  journalctl --since "$SINCE" -p warning --no-pager 2>&1 || echo "Note: journalctl returned a non-zero status."
} > "$REPORT_FILE"

echo "Report saved to: $REPORT_FILE"
