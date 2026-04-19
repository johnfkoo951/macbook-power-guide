#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Power: B (Generous)
# @raycast.mode compact

# Optional parameters:
# @raycast.icon 🔋
# @raycast.packageName Power Management

# Documentation:
# @raycast.description Battery preset B - generous (displaysleep 10m, sleep 60m). Meetings, long stand-by.
# @raycast.author joon_park
# @raycast.authorURL https://raycast.com/joon_park

sudo pmset -b sleep 60 disksleep 30 displaysleep 10 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 1 lessbright 1 \
  && echo "🔋 Power B (Generous) applied — displaysleep=10m, sleep=60m, powernap=on" \
  || echo "❌ Failed. Check sudoers NOPASSWD for /usr/bin/pmset."
