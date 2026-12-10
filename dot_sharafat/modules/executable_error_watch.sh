#!/bin/bash

source "$HOME/.sharafat/lib/utils.sh"
load_settings

STATE="$SHARAFAT_DIR/cache/error_watch.seen"
mkdir -p "$(dirname "$STATE")"
touch "$STATE"

if ! check_internet; then :; fi

failed=$(systemctl --user --failed --no-legend --plain | awk '{print $1}')
for unit in $failed; do
    key="unit:$unit"
    grep -qxF "$key" "$STATE" && continue
    echo "$key" >> "$STATE"
    log "ERRWATCH" "Failed unit: $unit"
    notify_fail "Service Failed" "$unit"
done

while IFS= read -r line; do
    [ -z "$line" ] && continue
    key="jnl:$(echo "$line" | md5sum | cut -c1-32)"
    grep -qxF "$key" "$STATE" && continue
    echo "$key" >> "$STATE"
    log "ERRWATCH" "$line"
    notify_journal "Journal Error" "$line"
done < <(journalctl --user -p err -S "-${ERRWATCH_WINDOW_MIN:-10}min" --no-pager -o short 2>/dev/null | grep -v '^-- ' | grep -v 'kwin_wayland')

tail -n 500 "$STATE" > "$STATE.tmp" && mv "$STATE.tmp" "$STATE"
