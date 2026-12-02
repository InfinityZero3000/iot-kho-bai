#!/bin/sh
# Dừng Node-RED, broker MQTT cục bộ và start.sh. (Wokwi tắt tay: F1 → "Wokwi: Stop Simulator")
pkill -f "sh .*start.sh"; pkill -f "node-red --userDir"; pkill -f "aedes start"
sleep 1
for p in 1880 1883; do lsof -nP -iTCP:$p -sTCP:LISTEN >/dev/null 2>&1 && echo "  ! cổng $p vẫn bận" || echo "  ✓ cổng $p đã giải phóng"; done
