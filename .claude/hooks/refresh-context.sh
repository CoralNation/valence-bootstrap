#!/bin/bash
# Debounced refresh-context — skips if last refresh was within the debounce window.
# Configure debounce interval (seconds) in .valence/config.yaml under hooks.refresh_debounce.
MARKER=".store/.context-refresh-timestamp"
DEBOUNCE=10

# Read debounce from config if available
if command -v python3 &>/dev/null && [ -f ".valence/config.yaml" ]; then
    CUSTOM=$(python3 -c "
import yaml, sys
try:
    c = yaml.safe_load(open('.valence/config.yaml'))
    print(c.get('hooks', {}).get('refresh_debounce', ''))
except: pass
" 2>/dev/null)
    if [ -n "$CUSTOM" ]; then
        DEBOUNCE=$CUSTOM
    fi
fi

NOW=$(date +%s)
if [ -f "$MARKER" ]; then
    LAST=$(cat "$MARKER" 2>/dev/null || echo 0)
    ELAPSED=$((NOW - LAST))
    if [ "$ELAPSED" -lt "$DEBOUNCE" ]; then
        exit 0
    fi
fi

echo "$NOW" > "$MARKER"
valence refresh-context --vault . >/dev/null 2>&1
exit 0
