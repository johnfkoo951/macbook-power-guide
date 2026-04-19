#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Power: A (Balanced)
# @raycast.mode compact

# Optional parameters:
# @raycast.icon ⚖️
# @raycast.packageName Power Management

# Documentation:
# @raycast.description Battery preset A - balanced (displaysleep 5m, sleep 30m). General daily use.
# @raycast.author joon_park
# @raycast.authorURL https://raycast.com/joon_park

sudo pmset -b sleep 30 disksleep 30 displaysleep 5 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 1 lessbright 1 \
  && echo "⚖️  Power A (Balanced) applied — displaysleep=5m, sleep=30m, powernap=on" \
  || echo "❌ Failed. Check sudoers NOPASSWD for /usr/bin/pmset."
