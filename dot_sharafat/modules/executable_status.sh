#!/bin/bash

source "$HOME/.sharafat/lib/utils.sh"
load_settings

svc=$(systemctl --user is-active sharafat.service)
echo "service: $svc"
echo "failed units: $(systemctl --user --failed --no-legend --plain | awk '{print $1}' | paste -sd, -)"
echo "--- last events:"
grep -E '\] \[(SYNC|GIT|ERRWATCH|MASTER)\]' "$SHARAFAT_DIR/automation.log" | tail -n 8 | cut -c1-160
echo "--- last errors:"
grep -E 'ERROR|SAFETY|Failed' "$SHARAFAT_DIR/automation.log" | tail -n 3 | cut -c1-160
echo "log size: $(du -h "$SHARAFAT_DIR/automation.log" | cut -f1)"
