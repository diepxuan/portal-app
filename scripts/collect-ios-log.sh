#!/usr/bin/env bash
#
# Thu log iPhone khi app tắt ngay khi mở — chạy trên MÁY MAC của Sếp.
#
# Vì sao cần script này: app tắt trước khi React render thì Metro console KHÔNG
# có log. Log đó nằm ở tầng native (Xcode console / devicectl / os_log). Phải
# lấy từ đó mới biết gốc.
#
# Cách dùng:
#   ./scripts/collect-ios-log.sh                # dùng UDID mặc định trong dev.sh
#   ./scripts/collect-ios-log.sh <UDID>         # chỉ định máy khác
#
# Script sẽ:
#   1. Kiểm tra môi trường (Mac, Xcode, thiết bị đã cắm)
#   2. Xoá app cũ để chắc chắn cài bản mới
#   3. Cài + mở app, đồng thời bắt log native
#   4. Lưu log ra .dev-logs/crash-<thời-gian>.log và in phần quan trọng
#
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
PROJECT_DIR="$(pwd)"
LOG_DIR="${PROJECT_DIR}/.dev-logs"
BUNDLE_ID="$(node -e "const c=require('./app.json');const e=c.expo||c;process.stdout.write((e.ios&&e.ios.bundleIdentifier)||'')" 2>/dev/null)"

step() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
ok()   { printf '    \033[32m%s\033[0m\n' "$1"; }
warn() { printf '    \033[33m%s\033[0m\n' "$1"; }
err()  { printf '    \033[31m%s\033[0m\n' "$1"; }

# UDID: tham số 1, hoặc máy đang cắm (nếu chỉ có đúng 1 iPhone).
if [ -n "${1:-}" ]; then
  DEVICE="$1"
else
  # Lấy UDID thật từ devicectl — KHÔNG đọc IOS_DEVICE trong dev.sh vì đó là
  # TÊN máy ("iPhone của Đức"), không phải UDID.
  DEVICE="$(xcrun devicectl list devices 2>/dev/null \
    | grep -iE 'iphone|ipad' \
    | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' \
    | head -1)"
fi

if [ -z "$DEVICE" ]; then
  err "Không tìm thấy iPhone nào đang cắm."
  warn "Cắm cáp, mở khoá máy, rồi chạy lại."
  warn "Hoặc truyền UDID: ./scripts/collect-ios-log.sh <UDID>"
  warn "Xem danh sách: xcrun devicectl list devices"
  exit 1
fi

mkdir -p "$LOG_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
LOG_FILE="${LOG_DIR}/crash-${STAMP}.log"

step "1. Kiểm tra môi trường"

if [ "$(uname -s)" != "Darwin" ]; then
  err "Script này phải chạy trên macOS (máy có Xcode)."
  exit 1
fi
ok "macOS"

if ! command -v xcrun >/dev/null 2>&1; then
  err "Không có xcrun — chưa cài Xcode Command Line Tools."
  exit 1
fi
ok "xcrun: $(xcrun --version 2>/dev/null | head -1)"

if ! command -v node >/dev/null 2>&1; then
  err "Không có node — chạy: brew install node"
  exit 1
fi
ok "node: $(node --version)"

if [ -z "$BUNDLE_ID" ]; then
  err "Không đọc được ios.bundleIdentifier từ app.json"
  exit 1
fi
ok "bundle: $BUNDLE_ID"

step "2. Thiết bị"

if ! xcrun devicectl list devices 2>/dev/null | grep -q "$DEVICE"; then
  err "Không thấy thiết bị $DEVICE."
  warn "Cắm iPhone bằng cáp, mở khoá máy, bấm 'Trust' nếu máy hỏi."
  warn "Xem danh sách: xcrun devicectl list devices"
  exit 1
fi
ok "thiết bị $DEVICE đã kết nối"

step "3. Kiểm tra app đã cài"

if xcrun devicectl device info apps --device "$DEVICE" 2>/dev/null | grep -q "$BUNDLE_ID"; then
  ok "app $BUNDLE_ID đã cài"
else
  warn "app CHƯA cài — chạy ./dev.sh start trước, rồi chạy lại script này."
  exit 1
fi

step "4. Chuẩn bị bắt log"

warn "Chuẩn bị: iPhone đang mở khoá, màn hình chính."
warn "Sau khi bấm Enter, script sẽ mở app và bắt log 20 giây."
warn "Nếu app tắt, KHÔNG cần làm gì — cứ để script chạy hết."
printf '\n    Bấm Enter để bắt đầu... '
read -r _

step "5. Bắt log (20 giây)"

# `--console` của devicectl phát log stdout/stderr của app.
# Chạy nền để còn launch app song song.
(
  xcrun devicectl device process launch \
    --console \
    --terminate-existing \
    --device "$DEVICE" \
    "$BUNDLE_ID" >"$LOG_FILE" 2>&1
) &
LAUNCH_PID=$!

sleep 20

kill "$LAUNCH_PID" 2>/dev/null
wait "$LAUNCH_PID" 2>/dev/null

step "6. Kết quả"

BYTES="$(wc -c <"$LOG_FILE" | tr -d ' ')"
ok "log: $LOG_FILE (${BYTES} bytes)"

if [ "$BYTES" -lt 50 ]; then
  warn "Log rỗng — app có thể chưa kịp ghi gì."
  warn "Thử lại, hoặc dùng cách Xcode (xem docs/DEBUG-CRASH.md §3)."
fi

printf '\n\033[1m--- 60 dòng cuối log ---\033[0m\n'
tail -60 "$LOG_FILE" 2>/dev/null || true

printf '\n\033[1m--- Dòng nghi lỗi (error/exception/fatal) ---\033[0m\n'
grep -inE "error|exception|fatal|crash|cannot find|undefined is not|invariant" "$LOG_FILE" 2>/dev/null | tail -20 || \
  err "Không thấy dòng lỗi rõ ràng trong log."

printf '\n'
ok "Gửi file log cho Bột: $LOG_FILE"
printf '\n'
