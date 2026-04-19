#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Power: Status
# @raycast.mode fullOutput

# Optional parameters:
# @raycast.icon 📊
# @raycast.packageName Power Management

# Documentation:
# @raycast.description Show current pmset settings (AC + Battery) and active sleep-prevention assertions.
# @raycast.author joon_park
# @raycast.authorURL https://raycast.com/joon_park

echo "=== Battery status ==="
pmset -g batt
echo ""
echo "=== Power settings (AC + Battery) ==="
pmset -g custom
echo ""
echo "=== Active sleep-prevention assertions ==="
pmset -g assertions | sed -n '/Listed by owning process/,/^Kernel/p' | head -40
