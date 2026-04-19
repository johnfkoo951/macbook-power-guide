#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Power: C (Endurance)
# @raycast.mode compact

# Optional parameters:
# @raycast.icon 🚀
# @raycast.packageName Power Management

# Documentation:
# @raycast.description Battery preset C - max endurance (sleep=0, displaysleep 15m, powernap off). Presentations, field work. High battery drain.
# @raycast.author joon_park
# @raycast.authorURL https://raycast.com/joon_park

sudo pmset -b sleep 0 disksleep 0 displaysleep 15 ttyskeepawake 1 tcpkeepalive 1 womp 0 powernap 0 lessbright 1 \
  && echo "🚀 Power C (Endurance) applied — sleep=∞, displaysleep=15m, powernap=OFF. ⚠️ High battery drain" \
  || echo "❌ Failed. Check sudoers NOPASSWD for /usr/bin/pmset."
