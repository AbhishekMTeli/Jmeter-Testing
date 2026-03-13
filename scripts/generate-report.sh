#!/bin/bash
# ============================================================
# generate-report.sh — Generate HTML Report from JTL file
# Usage: ./scripts/generate-report.sh <jtl-file> [report-dir]
# Example: ./scripts/generate-report.sh results/dev_20240115_143000.jtl
# ============================================================

set -e

JMETER_HOME=${JMETER_HOME:-/usr/local/apache-jmeter}
JTL_FILE=${1}
REPORT_DIR=${2:-"reports/report_$(date +"%Y%m%d_%H%M%S")"}

if [ -z "$JTL_FILE" ]; then
  echo "[ERROR] JTL file path required."
  echo "Usage: $0 <jtl-file> [report-dir]"
  exit 1
fi

if [ ! -f "$JTL_FILE" ]; then
  echo "[ERROR] JTL file not found: $JTL_FILE"
  exit 1
fi

if [ -d "$REPORT_DIR" ]; then
  echo "[WARN] Report dir exists, removing: $REPORT_DIR"
  rm -rf "$REPORT_DIR"
fi

mkdir -p "$REPORT_DIR"

echo "[INFO] Generating HTML report..."
echo "       Source : $JTL_FILE"
echo "       Output : $REPORT_DIR"

"$JMETER_HOME/bin/jmeter" \
  -g "$JTL_FILE" \
  -o "$REPORT_DIR"

echo "[DONE] Report ready: $REPORT_DIR/index.html"
