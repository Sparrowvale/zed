#!/bin/bash
# Rebase the Forge patches onto the latest upstream Zed
# Usage: ./scripts/rebase-forge.sh

set -e
cd "$(dirname "$0")/.."

echo "=== Fetching upstream Zed ==="
git remote add upstream https://github.com/zed-industries/zed.git 2>/dev/null || true
git fetch upstream

echo "=== Current HEAD ==="
git log --oneline -1

echo "=== Rebasing onto upstream/main ==="
if git rebase upstream/main; then
    echo "=== Rebase succeeded ==="
else
    echo "=== CONFLICT: Resolve manually, then: ==="
    echo "  git add <fixed files>"
    echo "  git rebase --continue"
    echo ""
    echo "Expected conflict files:"
    echo "  - crates/agent_ui/src/agent_panel.rs"
    echo "  - crates/agent_ui/src/conversation_view.rs"
    echo "  - crates/zed/src/main.rs (rare)"
    exit 1
fi

echo "=== Checking compilation with feature ==="
if cargo check --package zed --features external_websocket_sync 2>&1 | grep -q "error"; then
    echo "=== ERRORS after rebase ==="
    cargo check --package zed --features external_websocket_sync 2>&1 | grep "error\["
    echo "Fix the errors above, then commit and build."
    exit 1
fi

echo "=== Checking compilation without feature (stock behavior) ==="
if cargo check --package zed 2>&1 | grep -q "error"; then
    echo "=== ERRORS in stock build ==="
    cargo check --package zed 2>&1 | grep "error\["
    exit 1
fi

echo "=== All checks passed. Building release binary ==="
cargo build --package zed --features external_websocket_sync --release
echo "=== Done. Binary at target/release/zed ==="