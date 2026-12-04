#!/bin/sh
# Run the conformance checklist at all three loss settings and keep the raw
# output.
#
#   scripts/run_checklist.sh                       all eight cases
#   scripts/run_checklist.sh dev.quiz.networksclass-pg0.clemson.cloudlab.us:9100 34.8
#                                                  case 8 against a real cluster
#
# Case 8 needs no arguments: it starts its own responder and gives the path a
# known length with TRANSPORT_DELAY.  Pass a peer to measure a real distance
# instead; on that VM, first run:
#   python3 src/test_conformance.py --serve 9100

set -e
cd "$(dirname "$0")/.."

PEER="$1"
PING_MS="$2"
STAMP=$(date +%Y-%m-%d_%H%M)
OUT="documentation/report/checklist_${STAMP}.txt"
mkdir -p documentation/report

ARGS=""
if [ -n "$PEER" ]; then
  ARGS="--peer $PEER"
  [ -n "$PING_MS" ] && ARGS="$ARGS --ping-ms $PING_MS"
fi

{
  echo "host:   $(hostname)"
  echo "kernel: $(uname -srm)"
  echo "python: $(python3 --version 2>&1)"
  echo "date:   $(date -u) (UTC)"
  if [ -n "$PEER" ]; then
    echo
    echo "ping to $PEER:"
    ping -c 5 "$(echo "$PEER" | cut -d: -f1)" 2>&1 || true
  fi
  echo
  # The sweep sets TRANSPORT_LOSS itself, once per pass, and reports which
  # setting each block of results belongs to.
  python3 src/test_conformance.py $ARGS
} 2>&1 | tee "$OUT"

echo
echo "written to $OUT"
