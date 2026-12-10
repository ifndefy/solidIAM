#!/usr/bin/env bash

ROOT="$HOME/_Code"
mkdir -p "$ROOT/_nightly-logs"
LOG="$ROOT/_nightly-logs/$(date '+%F_%H-%M-%S').log"

for dir in "$ROOT"/*/; do
    if [ ! -d "$dir"/.git ]; then
        continue
    fi
    cd "$dir" || continue
    echo "== $(date '+%F %T') $dir" >> "$LOG"
    if [ -n "$(git status --porcelain)" ]; then
        git status --short >> "$LOG"
        git add -A
        git commit -m "Nightly - $(date '+%F')" >> "$LOG" 2>&1
    fi
    git push >> "$LOG" 2>&1
done