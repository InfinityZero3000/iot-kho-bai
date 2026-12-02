#!/bin/sh
# Khởi động toàn bộ: kiểm tra firmware, broker MQTT :1883, Node-RED :1880, mở giao diện.
# Wokwi chỉ bật được từ VS Code (cần license) nên script chỉ nhắc bước đó. Ctrl-C để dừng tất cả.
cd "$(dirname "$0")" || exit 1
ok() { printf '  ✓ %s\n' "$1"; }
die() { printf '  ✗ %s\n' "$1" >&2; exit 1; }
busy() { lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1; }

echo "== Kiểm tra =="
command -v node >/dev/null || die "thiếu Node.js 18+ (brew install node)"
ok "node $(node -v)"

if [ ! -f .pio/build/esp32dev/firmware.bin ] || [ src/main.cpp -nt .pio/build/esp32dev/firmware.bin ]; then
  PIO=$(command -v pio || ls ~/.platformio/penv/bin/pio 2>/dev/null)
  [ -n "$PIO" ] || die "firmware chưa build/đã cũ và không có pio (pip3 install platformio)"
  "$PIO" run || die "build firmware lỗi"
fi
ok "firmware .pio/build/esp32dev/firmware.bin"

[ -d node-red/.data/node_modules/node-red-dashboard ] || {
  mkdir -p node-red/.data && (cd node-red/.data && npm install node-red-dashboard) || die "cài node-red-dashboard lỗi"
}
ok "node-red-dashboard"

busy 1880 && die "cổng 1880 đang bị chiếm (Node-RED cũ?). Tắt rồi chạy lại để nạp flow mới"
busy 1883 && ok "broker :1883 đang chạy sẵn, dùng lại" || ok "broker :1883 sẽ được bật"

URL="file://$PWD/index.html"
( until curl -s -o /dev/null http://localhost:1880/ui/; do sleep 1; done  # Node-RED lên mất ~20s
  open -a "Visual Studio Code" "$PWD" 2>/dev/null  # Wokwi chỉ bật được trong VS Code
  for u in "$URL" "http://localhost:1880/ui" "http://localhost:1880/"; do open "$u" 2>/dev/null || xdg-open "$u" 2>/dev/null; done ) &

cat <<EOF

== Bước còn lại (tay) ==
  1. VS Code: F1 → "Wokwi: Start Simulator" (đợi Serial in "MQTT da ket noi")
  2. index.html → bấm "Live MQTT" → thử nút Tự động / Bật hết / Tắt hết
  Node-RED: dashboard http://localhost:1880/ui · editor http://localhost:1880/  (mở đồng thời được)
  Ctrl-C ở đây để dừng tất cả

EOF
exec sh node-red/start.sh
