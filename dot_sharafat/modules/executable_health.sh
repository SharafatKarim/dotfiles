#!/bin/bash

source "$HOME/.sharafat/lib/utils.sh"
load_settings

DISK_WARN="${DISK_WARN_PCT:-90}"
STATE="$SHARAFAT_DIR/cache/health.seen"
mkdir -p "$(dirname "$STATE")"
touch "$STATE"

warn_once() {
    local key="$1" title="$2" msg="$3"
    grep -qxF "$key" "$STATE" && return
    echo "$key" >> "$STATE"
    log "HEALTH" "$msg"
    notify_fail "$title" "$msg"
}

clear_once() {
    grep -vxF "$1" "$STATE" > "$STATE.tmp" 2>/dev/null; mv "$STATE.tmp" "$STATE"
}

pct=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if [ "$pct" -ge "$DISK_WARN" ]; then
    warn_once "disk:/" "Disk Low" "root disk ${pct}% used (>= ${DISK_WARN}%)"
else
    clear_once "disk:/"
fi

for m in "$HOME/mnt/drive-ug" "$HOME/mnt/drive-sharafat" "$HOME/mnt/mega-sharafat"; do
    key="mount:$m"
    if mountpoint -q "$m"; then
        clear_once "$key"
    else
        warn_once "$key" "Mount Down" "not mounted: $m"
    fi
done

hb="$SHARAFAT_DIR/cache/orch.heartbeat"
if [ -f "$hb" ]; then
    age=$(( $(date +%s) - $(cat "$hb") ))
    limit=$(( ${CHECK_INTERVAL:-1} * 60 * 3 ))
    if [ "$age" -gt "$limit" ]; then
        warn_once "orch:stale" "Orchestrator Stalled" "orchestrator heartbeat stale ${age}s (> ${limit}s)"
    else
        clear_once "orch:stale"
    fi
fi
