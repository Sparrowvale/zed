#!/bin/bash
# Build Forge Zed binary - runs independently of any session
cd /home/vamana/Projects/zed-stock
echo "Build started at $(date)" > /tmp/zed-build-status.txt
cargo build --package zed --features external_websocket_sync --release > /tmp/zed-build-log-final.txt 2>&1
EXIT_CODE=$?
echo "Build finished at $(date) with exit code $EXIT_CODE" >> /tmp/zed-build-status.txt
echo "EXIT_CODE=$EXIT_CODE" >> /tmp/zed-build-status.txt
if [ $EXIT_CODE -eq 0 ]; then
    echo "SUCCESS - Binary at target/release/zed" >> /tmp/zed-build-status.txt
    ls -lh target/release/zed >> /tmp/zed-build-status.txt
else
    echo "FAILED" >> /tmp/zed-build-status.txt
    tail -20 /tmp/zed-build-log-final.txt >> /tmp/zed-build-status.txt
fi