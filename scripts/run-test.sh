#!/bin/bash
# ============================================================
# run-test.sh — Execute JMeter Load Test
# Usage: ./scripts/run-test.sh [env] [test-plan]
# Example: ./scripts/run-test.sh staging LearnOn_SDET_LoadTest
# ============================================================

set -e

# --- Config ---
ENV=${1:-dev}
TEST_PLAN=${2:-LearnOn_SDET_LoadTest}
JMETER_HOME=${JMETER_HOME:-/usr/local/apache-jmeter}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

PROPERTIES_FILE="$PROJECT_DIR/config/${ENV}.properties"
JMX_FILE="$PROJECT_DIR/test-plans/${TEST_PLAN}.jmx"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
RESULTS_FILE="$PROJECT_DIR/results/${ENV}_${TIMESTAMP}.jtl"
REPORT_DIR="$PROJECT_DIR/reports/${ENV}_${TIMESTAMP}"

# --- Validation ---
if [ ! -f "$PROPERTIES_FILE" ]; then
  echo "[ERROR] Properties file not found: $PROPERTIES_FILE"
  exit 1
fi

if [ ! -f "$JMX_FILE" ]; then
  echo "[ERROR] Test plan not found: $JMX_FILE"
  exit 1
fi

if [ ! -f "$JMETER_HOME/bin/jmeter" ]; then
  echo "[ERROR] JMeter not found at: $JMETER_HOME"
  echo "        Set JMETER_HOME env variable or install JMeter."
  exit 1
fi

# --- Create output dirs ---
mkdir -p "$PROJECT_DIR/results"
mkdir -p "$REPORT_DIR"

echo "============================================================"
echo "  JMeter SDET Load Test Runner"
echo "  Environment : $ENV"
echo "  Test Plan   : $TEST_PLAN"
echo "  Results     : $RESULTS_FILE"
echo "  Report      : $REPORT_DIR"
echo "============================================================"

# --- Run JMeter (non-GUI) ---
"$JMETER_HOME/bin/jmeter" \
  -n \
  -t "$JMX_FILE" \
  -q "$PROPERTIES_FILE" \
  -l "$RESULTS_FILE" \
  -e \
  -o "$REPORT_DIR" \
  -Jenv="$ENV" \
  -Jtimestamp="$TIMESTAMP"

EXIT_CODE=$?

echo ""
if [ $EXIT_CODE -eq 0 ]; then
  echo "[PASS] Test completed successfully."
  echo "[INFO] HTML Report: $REPORT_DIR/index.html"
else
  echo "[FAIL] Test run exited with code: $EXIT_CODE"
fi

exit $EXIT_CODE
