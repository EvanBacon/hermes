#!/bin/bash
#
# countPrimes Benchmark - Compares Static Hermes, Node.js, and Bun
#
# Usage: ./run-benchmark.sh
#

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HERMES_ROOT="$(dirname "$SCRIPT_DIR")"
SHERMES="$HERMES_ROOT/build/bin/shermes"

# Check for shermes
if [ ! -x "$SHERMES" ]; then
    echo "Error: shermes not found at $SHERMES"
    echo "Build it with: cmake -B build -G Ninja && cmake --build build --target shermes"
    exit 1
fi

# Check for node
if ! command -v node &> /dev/null; then
    echo "Warning: node not found, skipping Node.js benchmark"
    HAS_NODE=0
else
    HAS_NODE=1
    NODE_VERSION=$(node --version)
fi

# Check for bun
if ! command -v bun &> /dev/null; then
    echo "Warning: bun not found, skipping Bun benchmark"
    HAS_BUN=0
else
    HAS_BUN=1
    BUN_VERSION=$(bun --version)
fi

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           countPrimes Benchmark - JS Runtime Comparison      ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Helper to extract time from output
extract_time() {
    echo "$1" | grep "$2)" | head -1 | sed 's/.*: \([0-9]*\)ms/\1/'
}

# Run Hermes typed benchmark
echo "Running Static Hermes (typed)..."
HERMES_OUT=$("$SHERMES" -typed -parse-flow -O "$SCRIPT_DIR/countprimes-best.js" -exec 2>&1)
HERMES_10K=$(extract_time "$HERMES_OUT" "10000")
HERMES_100K=$(extract_time "$HERMES_OUT" "100000")
HERMES_1M=$(extract_time "$HERMES_OUT" "1000000")

# Run Node.js benchmark
if [ $HAS_NODE -eq 1 ]; then
    echo "Running Node.js $NODE_VERSION..."
    NODE_OUT=$(node "$SCRIPT_DIR/countprimes-best-node.js" 2>&1)
    NODE_10K=$(extract_time "$NODE_OUT" "10000")
    NODE_100K=$(extract_time "$NODE_OUT" "100000")
    NODE_1M=$(extract_time "$NODE_OUT" "1000000")
else
    NODE_10K="-"
    NODE_100K="-"
    NODE_1M="-"
fi

# Run Bun benchmark
if [ $HAS_BUN -eq 1 ]; then
    echo "Running Bun $BUN_VERSION..."
    BUN_OUT=$(bun "$SCRIPT_DIR/countprimes-best-node.js" 2>&1)
    BUN_10K=$(extract_time "$BUN_OUT" "10000")
    BUN_100K=$(extract_time "$BUN_OUT" "100000")
    BUN_1M=$(extract_time "$BUN_OUT" "1000000")
else
    BUN_10K="-"
    BUN_100K="-"
    BUN_1M="-"
fi

echo ""
echo "┌─────────────────────────┬──────────────┬──────────────┬──────────────┐"
echo "│ Benchmark               │ Hermes Typed │ Node.js      │ Bun          │"
echo "├─────────────────────────┼──────────────┼──────────────┼──────────────┤"
printf "│ countPrimes(10k) x100   │ %10sms │ %10sms │ %10sms │\n" "$HERMES_10K" "$NODE_10K" "$BUN_10K"
printf "│ countPrimes(100k) x20   │ %10sms │ %10sms │ %10sms │\n" "$HERMES_100K" "$NODE_100K" "$BUN_100K"
printf "│ countPrimes(1M) x2      │ %10sms │ %10sms │ %10sms │\n" "$HERMES_1M" "$NODE_1M" "$BUN_1M"
echo "└─────────────────────────┴──────────────┴──────────────┴──────────────┘"

# Calculate relative performance for 1M test
echo ""
echo "Relative Performance (1M primes):"

if [ $HAS_BUN -eq 1 ] && [ "$BUN_1M" != "-" ] && [ "$BUN_1M" -gt 0 ]; then
    HERMES_REL=$(echo "scale=2; $HERMES_1M / $BUN_1M" | bc)
    echo "  Hermes vs Bun:    ${HERMES_REL}x ($(echo "scale=0; ($BUN_1M - $HERMES_1M) * 100 / $BUN_1M" | bc)% $([ $HERMES_1M -lt $BUN_1M ] && echo "faster" || echo "slower"))"
fi

if [ $HAS_NODE -eq 1 ] && [ "$NODE_1M" != "-" ] && [ "$NODE_1M" -gt 0 ]; then
    if [ $HAS_BUN -eq 1 ] && [ "$BUN_1M" != "-" ]; then
        NODE_REL=$(echo "scale=2; $NODE_1M / $BUN_1M" | bc)
        echo "  Node.js vs Bun:   ${NODE_REL}x ($(echo "scale=0; ($BUN_1M - $NODE_1M) * 100 / $BUN_1M" | bc)% $([ $NODE_1M -lt $BUN_1M ] && echo "faster" || echo "slower"))"
    fi
    HERMES_VS_NODE=$(echo "scale=0; ($NODE_1M - $HERMES_1M) * 100 / $NODE_1M" | bc)
    echo "  Hermes vs Node:   $(echo "scale=2; $HERMES_1M / $NODE_1M" | bc)x ($HERMES_VS_NODE% $([ $HERMES_1M -lt $NODE_1M ] && echo "faster" || echo "slower"))"
fi

echo ""
echo "Versions:"
echo "  Hermes: Static Hermes (typed mode, -O optimization)"
[ $HAS_NODE -eq 1 ] && echo "  Node.js: $NODE_VERSION"
[ $HAS_BUN -eq 1 ] && echo "  Bun: $BUN_VERSION"
echo ""
