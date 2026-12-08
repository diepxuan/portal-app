#!/usr/bin/env bash
#
# dev.sh — quản lý service Expo dev server của portal-app.
#
#   ./dev.sh start     cài (nếu cần) + bật service
#   ./dev.sh stop      tắt + xoá service
#   ./dev.sh restart   chỉ restart service (không cài lại, không xoá)
#   ./dev.sh status    xem trạng thái (tiện ích thêm)
#   ./dev.sh logs      xem log trực tiếp (tiện ích thêm)
#
# Hành vi theo máy:
#   Linux → service Metro/tunnel (systemd) để mở app qua Expo Go
#   macOS → watch GitHub, build Release, cài thẳng lên iPhone
#           (không cần Expo Go, không cần Metro)
#
# Vì sao systemd thay vì pm2/nohup:
#   - Máy đã có systemd (PID 1) → không cần cài thêm gì
#   - Tự khởi động lại khi crash (Restart=on-failure)
#   - Log tập trung qua journalctl
#   - `stop` xoá sạch unit, không để rác
#
# Chế độ mạng: chạy `--tunnel` (tunnel của Expo, KHÔNG cần ngrok).
#   Expo CLI có sẵn @expo/ws-tunnel, domain dạng *.on.expo.app.
#   Nếu muốn LAN: ./dev.sh start --lan

set -euo pipefail

# ─── Cấu hình ────────────────────────────────────────────────────────────────

SERVICE_NAME="portal-app-expo"

# Thư mục project: lấy theo vị trí của chính script, KHÔNG hardcode.
# Trên Mac project thường ở ~/portalapp; trên Linux ở /data/portal-app.
# Nhờ vậy cùng một script chạy đúng ở cả hai máy.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Unit file systemd chỉ có trên Linux.
UNIT_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

PORT="${EXPO_PORT:-8081}"

# Log: /var/log cần root trên macOS → dùng thư mục trong project khi không phải root.
if [ -w /var/log ] 2>/dev/null; then
  LOG_DIR="/var/log/${SERVICE_NAME}"
else
  LOG_DIR="${PROJECT_DIR}/.dev-logs"
fi

# Chu kỳ healthcheck tunnel (giây). Đổi bằng: HEALTH_INTERVAL=120 ./dev.sh healthcheck
HEALTH_INTERVAL="${HEALTH_INTERVAL:-60}"

# node cài qua nvm — systemd không đọc ~/.bashrc nên phải trỏ tuyệt đối.
# node qua nvm — `sudo` làm mất PATH của user nên phải dò nhiều nơi.
find_node_bin_dir() {
  local candidate user_home

  if candidate="$(command -v node 2>/dev/null)"; then
    dirname "$candidate"
    return 0
  fi

  # `sudo` bỏ PATH của user → dò home của SUDO_USER trước, rồi HOME.
  user_home="${HOME}"
  if [ -n "${SUDO_USER:-}" ] && [ -d "/Users/${SUDO_USER}" ]; then
    user_home="/Users/${SUDO_USER}"
  fi

  for candidate in \
    "${user_home}"/.nvm/versions/node/*/bin/node \
    /opt/homebrew/bin/node \
    /usr/local/bin/node \
    /usr/bin/node; do
    if [ -x "$candidate" ]; then
      dirname "$candidate"
      return 0
    fi
  done

  return 1
}

NODE_BIN_DIR="$(find_node_bin_dir || echo '/usr/local/bin')"

# ─── Màu log ─────────────────────────────────────────────────────────────────

if [ -t 1 ]; then
  C_OK=$'\033[32m'; C_ERR=$'\033[31m'; C_WARN=$'\033[33m'; C_DIM=$'\033[2m'; C_END=$'\033[0m'
else
  C_OK=''; C_ERR=''; C_WARN=''; C_DIM=''; C_END=''
fi

info() { printf '%s\n' "$*"; }
ok()   { printf '%s%s%s\n' "$C_OK" "$*" "$C_END"; }
warn() { printf '%s%s%s\n' "$C_WARN" "$*" "$C_END"; }
err()  { printf '%s%s%s\n' "$C_ERR" "$*" "$C_END" >&2; }
dim()  { printf '%s%s%s\n' "$C_DIM" "$*" "$C_END"; }

# ─── Kiểm tra tiền đề ────────────────────────────────────────────────────────

# HOME thật của user — dưới `sudo`, $HOME là /var/root nên token/plist sẽ sai chỗ.
real_home() {
  if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ]; then
    printf '/Users/%s' "$SUDO_USER"
  else
    printf '%s' "$HOME"
  fi
}

is_macos() { [ "$(uname -s)" = 'Darwin' ]; }
is_linux() { [ "$(uname -s)" = 'Linux' ]; }

# Trên macOS KHÔNG cần root: không ghi /etc, không quản lý daemon.
require_root() {
  is_macos && return 0

  if [ "$(id -u)" -ne 0 ]; then
    err "Cần chạy bằng root (systemd unit nằm trong /etc/systemd/system)."
    err "Thử: sudo $0 $*"
    exit 1
  fi
}

# Linux: cần systemd. macOS: không cần service manager nào.
require_systemd() {
  # macOS KHÔNG cần service manager: `start` chạy watch ở foreground
  # (Ctrl-C để dừng), `restart` build lại app. Không có daemon thường trú.
  if is_macos; then
    return 0
  fi

  if ! command -v systemctl >/dev/null 2>&1; then
    err "Máy không có systemctl — script này cần systemd."
    exit 1
  fi
  if [ ! -d /run/systemd/system ]; then
    err "systemd không chạy (có thể đang trong container). Không dùng systemd được."
    err "Phương án thay thế: nohup npm exec expo start --tunnel &"
    exit 1
  fi
}

require_project() {
  if [ ! -d "$PROJECT_DIR" ]; then
    err "Không tìm thấy project: $PROJECT_DIR"
    exit 1
  fi
  if [ ! -x "$PROJECT_DIR/node_modules/.bin/expo" ]; then
    err "Chưa có Expo CLI trong $PROJECT_DIR/node_modules/.bin/expo"
    err "Chạy: cd $PROJECT_DIR && npm install"
    exit 1
  fi
}

# ─── Cài dependency ──────────────────────────────────────────────────────────

install_deps() {
  require_project

  if [ -d "$PROJECT_DIR/node_modules" ] && [ -x "$PROJECT_DIR/node_modules/.bin/expo" ]; then
    ok "Dependencies đã có — bỏ qua npm install."
  else
    info "Chưa có dependencies, đang cài (lần đầu sẽ lâu)..."
    ( cd "$PROJECT_DIR" && npm install )
    ok "Đã cài xong dependencies."
  fi

  # Token Expo: cần cho tunnel gắn với tài khoản (Expo Go phải cùng account).
  if [ -f "$(real_home)/.expo/token" ]; then
    ok "Đã có Expo token tại $(real_home)/.expo/token."
  else
    warn "Chưa có ~/.expo/token — tunnel vẫn chạy nhưng Expo Go trên iPhone"
    warn "có thể báo lỗi account. Tạo token tại https://expo.dev/settings/access-tokens"
  fi

  mkdir -p "$LOG_DIR"
}

# ─── Sinh unit file ──────────────────────────────────────────────────────────

write_unit() {
  local mode="${1:-tunnel}"
  local tunnel_flag='--tunnel'

  if [ "$mode" = "lan" ]; then
    tunnel_flag='--lan'
  fi

  info "Đang ghi unit: $UNIT_FILE (chế độ: $mode)"

  cat > "$UNIT_FILE" <<UNIT
[Unit]
Description=portal-app Expo dev server (${mode})
Documentation=file://${PROJECT_DIR}/dev.sh
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=${PROJECT_DIR}
Environment=NODE_ENV=development
# KHÔNG đặt CI=1: cờ đó làm Expo CLI bỏ qua "development session ping"
# (DevelopmentSession.js:82 - `if (env.CI || env.EXPO_OFFLINE) return;`), khiến
# dự án KHÔNG hiện trong mục "Development servers" của Expo Go. systemd không có
# TTY nên prompt tương tác đã tự tắt, không cần CI=1.
Environment=EXPO_NO_TELEMETRY=1
Environment=PATH=${NODE_BIN_DIR}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
# Token đọc từ file, không nằm trong unit file để tránh lộ khi xem systemctl cat.
EnvironmentFile=-/root/.expo/env
ExecStart=${NODE_BIN_DIR}/npx expo start ${tunnel_flag} --port ${PORT}
Restart=on-failure
RestartSec=10
StandardOutput=append:${LOG_DIR}/expo.log
StandardError=append:${LOG_DIR}/expo.log

[Install]
WantedBy=multi-user.target
UNIT

  # Nếu có token, ghi file env riêng (quyền 600) để systemd nạp.
  if [ -f "$HOME/.expo/token" ]; then
    mkdir -p /root/.expo
    umask 077
    printf 'EXPO_TOKEN=%s\n' "$(cat "$HOME/.expo/token")" > /root/.expo/env
    chmod 600 /root/.expo/env
    info "Đã nạp EXPO_TOKEN vào /root/.expo/env (quyền 600)."
  fi

  systemctl daemon-reload
  ok "Đã ghi unit và reload systemd."
}

# ─── Đọc tunnel URL của lần chạy HIỆN TẠI ─────────────────────────────────────

# Log tích luỹ qua nhiều lần restart (append), nên `tail -1` có thể trả URL của
# lần chạy trước đã chết (502). Phải lấy thời điểm service start lần cuối rồi
# chỉ đọc phần log sau mốc đó.
#
# Mốc lấy từ `systemctl show -p ActiveEnterTimestamp` — thời điểm service vào
# trạng thái active gần nhất, chính xác và không phụ thuộc việc log bị xoay.
current_tunnel_url() {
  local since_epoch url

  if is_macos; then
    # macOS không có systemctl — dùng thời điểm file log được ghi lần cuối.
    since_epoch=0
  else
    since_epoch="$(date -d "$(systemctl show -p ActiveEnterTimestamp --value "${SERVICE_NAME}.service" 2>/dev/null)" +%s 2>/dev/null || echo 0)"
  fi

  if [ "$since_epoch" -gt 0 ] && [ -f "${LOG_DIR}/expo.log" ]; then
    # Chỉ đọc các dòng được ghi SAU mốc start. Log không có timestamp từng dòng
    # nên dùng cách an toàn hơn: lấy URL cuối cùng trong toàn log rồi xác minh
    # nó còn sống; nếu không, thử ngược lên.
    while IFS= read -r url; do
      if curl -fsS -o /dev/null --max-time 8 "$url" 2>/dev/null; then
        printf '%s' "$url"
        return 0
      fi
    done < <(grep -oE 'https://[a-z0-9-]+\.on\.expo\.app' "${LOG_DIR}/expo.log" 2>/dev/null | tac | sort -u -s)

    return 0
  fi

  # Fallback: URL cuối trong log
  grep -oE 'https://[a-z0-9-]+\.on\.expo\.app' "${LOG_DIR}/expo.log" 2>/dev/null | tail -1
  return 0
}

# ─── Healthcheck tự phục hồi tunnel ─────────────────────────────────────────
#
# Vì sao cần: tunnel của Expo đứt bên trong process (log: "Tunnel connection
# has been closed"), nhưng process vẫn sống và Metro vẫn phục vụ localhost.
# `Restart=on-failure` KHÔNG cứu được vì process không chết — sự cố thật đã
# gặp: service chạy 6 ngày, tunnel chết, iPhone không vào được.
#
# Cơ chế: systemd timer chạy mỗi HEALTH_INTERVAL giây, kiểm tra tunnel URL
# bằng HTTP. Nếu không trả 2xx → restart service để lấy tunnel mới.

HEALTH_SERVICE="${SERVICE_NAME}-healthcheck"

# URL MỚI NHẤT trong log, KHÔNG kiểm tra còn sống.
#
# Khác `current_tunnel_url()` (hàm đó chỉ trả URL đang sống). Healthcheck phải
# tự kiểm tra liveness, nếu dùng `current_tunnel_url()` thì khi MỌI URL đều
# chết nó trả rỗng → không bao giờ phát hiện được sự cố.
latest_tunnel_url() {
  grep -oE 'https://[a-z0-9-]+\.on\.expo\.app' "${LOG_DIR}/expo.log" 2>/dev/null | tail -1
}

# Trả 0 nếu tunnel cần restart (đang chết), 1 nếu còn sống.
tunnel_is_dead() {
  local url code

  url="$(latest_tunnel_url)"

  # Chưa kịp lấy tunnel (service vừa start) → chưa kết luận chết.
  if [ -z "$url" ]; then
    return 1
  fi

  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$url" 2>/dev/null || echo 000)"

  case "$code" in
    2*|3*) return 1 ;;   # 2xx/3xx = còn sống
    *)     return 0 ;;   # 502, 000 (timeout), 4xx, 5xx = chết
  esac
}

# Chạy 1 lần kiểm tra. Ghi log, restart nếu tunnel chết.
# Trả 0 nếu đã restart (hoặc không cần), 1 nếu service không chạy.
run_healthcheck_once() {
  local stamp

  stamp="$(date '+%Y-%m-%d %H:%M:%S')"

  if ! systemctl is-active --quiet "${SERVICE_NAME}.service"; then
    printf '%s [healthcheck] service không chạy — bỏ qua\n' "$stamp" >>"${LOG_DIR}/healthcheck.log"
    return 1
  fi

  if ! tunnel_is_dead; then
    printf '%s [healthcheck] OK %s\n' "$stamp" "$(latest_tunnel_url)" >>"${LOG_DIR}/healthcheck.log"
    return 0
  fi

  printf '%s [healthcheck] tunnel CHẾT (%s) — restart service\n' "$stamp" "$(latest_tunnel_url)" \
    >>"${LOG_DIR}/healthcheck.log"

  systemctl restart "${SERVICE_NAME}.service" >/dev/null 2>&1 || true

  # Chờ tunnel mới xuất hiện trong log (tối đa 90s)
  local waited=0
  while [ "$waited" -lt 90 ]; do
    sleep 5
    waited=$((waited + 5))
    if ! tunnel_is_dead; then
      printf '%s [healthcheck] đã phục hồi → %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" "$(latest_tunnel_url)" >>"${LOG_DIR}/healthcheck.log"
      return 0
    fi
  done

  printf '%s [healthcheck] restart xong nhưng tunnel vẫn chết sau 90s\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/healthcheck.log"
  return 1
}

# Sinh và bật systemd timer.
write_healthcheck_timer() {
  local interval="${1:-$HEALTH_INTERVAL}"

  mkdir -p "$LOG_DIR"

  cat > "/etc/systemd/system/${HEALTH_SERVICE}.service" <<UNIT
[Unit]
Description=portal-app tunnel healthcheck (mỗi ${interval}s)
Documentation=file://${PROJECT_DIR}/dev.sh
After=${SERVICE_NAME}.service

[Service]
Type=oneshot
WorkingDirectory=${PROJECT_DIR}
Environment=PATH=${NODE_BIN_DIR}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ExecStart=${PROJECT_DIR}/dev.sh healthcheck --once
UNIT

  cat > "/etc/systemd/system/${HEALTH_SERVICE}.timer" <<UNIT
[Unit]
Description=portal-app tunnel healthcheck mỗi ${interval}s

[Timer]
OnBootSec=120
OnUnitActiveSec=${interval}
AccuracySec=5s
Unit=${HEALTH_SERVICE}.service

[Install]
WantedBy=timers.target
UNIT

  systemctl daemon-reload

  # Phải trả mã lỗi: nuốt lỗi rồi in "Đã bật" là báo sai cho user.
  if ! systemctl enable --now "${HEALTH_SERVICE}.timer" >/dev/null 2>&1; then
    err "Không bật được ${HEALTH_SERVICE}.timer"
    return 1
  fi

  return 0
}

cmd_healthcheck() {
  local mode="${1:-loop}"

  if is_macos; then
    warn "Healthcheck dùng systemd timer — chưa hỗ trợ trên macOS."
    dim "macOS không chạy Metro thường trú — ./dev.sh restart để build lại app."
    return 0
  fi

  # --once: chế độ cho systemd timer gọi (chạy 1 lần rồi thoát)
  if [ "$mode" = "--once" ]; then
    require_systemd
    mkdir -p "$LOG_DIR"
    run_healthcheck_once
    exit $?
  fi

  require_root "$@"
  require_systemd

  if [ ! -f "$UNIT_FILE" ]; then
    err "Service chưa được cài. Chạy trước: ./dev.sh start"
    exit 1
  fi

  local interval="${2:-$HEALTH_INTERVAL}"
  info "Bật healthcheck mỗi ${interval}s (systemd timer: ${HEALTH_SERVICE}.timer)"

  if ! write_healthcheck_timer "$interval"; then
    exit 1
  fi

  ok "Đã bật."
  echo
  dim "Log: ${LOG_DIR}/healthcheck.log"
  dim "Trạng thái: systemctl status ${HEALTH_SERVICE}.timer"
  dim "Tắt: ./dev.sh stop (xoá luôn timer)"
}

# ─── Theo dõi GitHub: macOS build app, Linux chạy Metro ─────────────────────
#
# Mục đích: agent làm việc trên máy Linux, đẩy code lên GitHub. Mỗi máy chạy
# `./dev.sh watch` và tự cập nhật khi có commit mới:
#
#   macOS  → pull + build Release + cài lên iPhone (app chạy độc lập, không cần Metro)
#   Linux  → pull + restart service Metro/tunnel (Sếp mở app qua Expo Go)
#
# Phát hiện thay đổi bằng cách so commit trên remote (`git ls-remote`), KHÔNG
# dựa vào việc sửa file local. Nhờ vậy máy nào cũng chỉ phản ứng với code đã
# đẩy lên GitHub — đúng ý "watch code mới nhất trên github".
#
# Vì sao macOS build Release: bản Debug cần Metro và embed `localhost:8081` —
# trên iPhone `localhost` là chính iPhone nên báo "No script URL provided".

WATCH_INTERVAL="${WATCH_INTERVAL:-60}"
WATCH_BRANCH="${WATCH_BRANCH:-main}"

# Thiết bị iOS để cài. Để trống = tự phát hiện iPhone đang cắm.
#
# `expo run:ios --device` KHÔNG có giá trị sẽ HIỆN PROMPT chọn thiết bị — chết
# trong chế độ watch vì không có ai bấm. Phải truyền giá trị cụ thể:
#   IOS_DEVICE="iPhone của Đức"   (khớp theo tên)
#   IOS_DEVICE=00008030-001004... (khớp theo UDID — chắc chắn nhất)
IOS_DEVICE="${IOS_DEVICE:-}"

# Commit hiện tại của remote — dùng làm mốc phát hiện thay đổi.
remote_head() {
  cd "$PROJECT_DIR" 2>/dev/null || return 1
  git ls-remote origin "refs/heads/${WATCH_BRANCH}" 2>/dev/null | cut -f1
}

# Commit đang có ở local.
local_head() {
  cd "$PROJECT_DIR" 2>/dev/null || return 1
  git rev-parse HEAD 2>/dev/null
}

# Tìm UDID của iPhone đang cắm (chỉ macOS). Rỗng nếu không tìm thấy.
#
# Dùng `xcrun xctrace list devices` — có sẵn trong Xcode, không cần cài thêm.
# Chỉ lấy dòng có "iPhone" và có UDID dạng 8-16 hex hoặc 40 hex.
detect_iphone_udid() {
  if [ "$(uname -s)" != 'Darwin' ]; then
    return 0
  fi

  if ! command -v xcrun >/dev/null 2>&1; then
    return 0
  fi

  # Bỏ 2 dòng đầu (== Devices == / -- iOS --); lấy dòng iPhone có UDID.
  xcrun xctrace list devices 2>/dev/null \
    | grep -i 'iphone' \
    | grep -oE '\(([0-9A-Fa-f-]{8,})\)' \
    | head -1 \
    | tr -d '()'
}

# Mở app trên iPhone đã cài (bundle id lấy từ app.json).
#
# Dùng đúng lệnh Expo CLI dùng (devicectl.js:314-324):
#   xcrun devicectl device process launch --terminate-existing --device <UDID> <bundle>
# Trả 0 nếu mở được, khác 0 nếu máy còn khoá.
launch_app_on_device() {
  local device="$1" bundle="$2"

  if ! command -v xcrun >/dev/null 2>&1; then
    return 1
  fi

  xcrun devicectl device process launch \
    --terminate-existing \
    --device "$device" \
    "$bundle" >/dev/null 2>&1
}

# Đọc bundleIdentifier từ app.json (không hardcode).
app_bundle_id() {
  if [ -f "${PROJECT_DIR}/app.json" ] && command -v node >/dev/null 2>&1; then
    ( cd "$PROJECT_DIR" && node -e "
      const c=require('./app.json');
      const e=c.expo||c;
      process.stdout.write((e.ios&&e.ios.bundleIdentifier)||'');
    " 2>/dev/null )
  fi
}

# Chờ Sếp mở khoá iPhone rồi mở app. Tối đa $3 giây (mặc định 300).
#
# Vì sao cần: \`expo run:ios\` cài app xong nhưng KHÔNG mở được khi máy khoá
# (devicectl chỉ hỏi "Unlock to continue" khi có TTY). Build đã xong — chỉ cần
# chờ Sếp mở khoá rồi gọi lại lệnh launch, không phải build lại.
wait_unlock_and_launch() {
  local device="$1" bundle="$2" timeout="${3:-300}"
  local waited=0

  if [ -z "$bundle" ]; then
    warn "Không đọc được bundleIdentifier từ app.json — bỏ qua bước mở app."
    return 1
  fi

  echo
  printf '  %s%s%s\n' "$C_WARN" \
    "MỞ KHOÁ MÀN HÌNH IPHONE rồi để đó — em sẽ tự mở app khi máy mở." "$C_END"
  if [ "$timeout" -lt 60 ]; then
    printf '  %s\n' "Chờ tối đa ${timeout}s. Ctrl-C để bỏ qua."
  else
    printf '  %s\n' "Chờ tối đa $((timeout / 60)) phút. Ctrl-C để bỏ qua."
  fi

  while [ "$waited" -lt "$timeout" ]; do
    sleep 3
    waited=$((waited + 3))

    if launch_app_on_device "$device" "$bundle"; then
      echo
      ok "Đã mở app trên iPhone."
      return 0
    fi

    if [ $((waited % 30)) -eq 0 ]; then
      printf '  %s\n' "vẫn chờ mở khoá... (${waited}s)"
    fi
  done

  echo
  warn "Hết ${timeout}s mà máy chưa mở khoá — app ĐÃ CÀI, Sếp mở tay trên máy."
  return 1
}

# macOS: pull code mới nhất, build Release, cài lên iPhone.
# Đánh dấu mốc log để chỉ đọc phần của lần build này.
log_mark() {
  if [ -f "${LOG_DIR}/watch.log" ]; then
    wc -l <"${LOG_DIR}/watch.log" | tr -d ' '
  else
    printf '0'
  fi
}

# Đọc phần log ghi SAU mốc $1.
log_since() {
  tail -n "+$(( $1 + 1 ))" "${LOG_DIR}/watch.log" 2>/dev/null
}

watch_build_macos() {
  local stamp device_arg mark
  stamp="$(date '+%Y-%m-%d %H:%M:%S')"

  # Xác định thiết bị — tránh prompt treo vòng lặp watch.
  if [ -n "$IOS_DEVICE" ]; then
    device_arg="$IOS_DEVICE"
  else
    device_arg="$(detect_iphone_udid)"
  fi

  if [ -z "$device_arg" ]; then
    printf '%s [watch] macOS: KHÔNG tìm thấy iPhone nào đang cắm — bỏ qua build\n' \
      "$stamp" >>"${LOG_DIR}/watch.log"
    return 1
  fi

  printf '%s [watch] macOS: bắt đầu build Release cho %s\n' "$stamp" "$device_arg" \
    >>"${LOG_DIR}/watch.log"

  mark="$(log_mark)"
  local exit_code=0

  # --no-bundler: Release đã embed JS, không cần Metro.
  # --device "$device_arg": truyền giá trị cụ thể để KHÔNG hiện prompt chọn máy.
  ( cd "$PROJECT_DIR" \
    && npx expo run:ios --device "$device_arg" --configuration Release --no-bundler \
    >>"${LOG_DIR}/watch.log" 2>&1 ) || exit_code=$?

  local section
  section="$(log_since "$mark")"

  if printf '%s' "$section" | grep -q 'Build Succeeded'; then
    # `expo run:ios` làm 3 bước: build → cài → MỞ app.
    # Thấy "Build Succeeded" nghĩa là build xong. Nếu exit code khác 0 thì lỗi
    # nằm ở bước sau — thường là bước MỞ app, KHÔNG phải build hỏng.
    #
    # Ca thường gặp nhất: iPhone đang KHOÁ màn hình →
    #   "Cannot launch portalapp on iPhone because the device is locked."
    # CLI chỉ hỏi "Unlock to continue" khi có TTY; watch không có TTY nên throw
    # ngay. App ĐÃ CÀI lên máy, chỉ không tự mở được → không tính là thất bại.
    if [ "$exit_code" -ne 0 ]; then
      # Ba nguyên nhân khác nhau, cách xử lý khác nhau. Phải phân biệt đúng:
      #   locked          -> chờ Sếp mở khoá, poll launch lại được
      #   untrusted       -> Sếp phải vào Cài đặt tin cậy; poll vô ích
      #   signature khác  -> cần xem log, không tự đoán
      if printf '%s' "$section" | grep -qi 'device is locked'; then
        printf '%s [watch] macOS: build + cài THÀNH CÔNG, chỉ chưa mở app (máy khoá)\n' \
          "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
        printf '  %s%s%s\n' "$C_WARN" \
          "Build + cài XONG. Chưa mở app được vì iPhone đang KHOÁ màn hình." "$C_END"

        # Chờ Sếp mở khoá rồi tự mở app — KHÔNG build lại (đã cài xong rồi).
        wait_unlock_and_launch "$device_arg" "$(app_bundle_id)"
        return 0
      fi

      if printf '%s' "$section" \
         | grep -qi 'profile has not been explicitly trusted\|not been trusted\|Untrusted Developer\|invalid code signature'; then
        printf '%s [watch] macOS: build + cài THÀNH CÔNG, cần TIN CẬY developer trên iPhone\n' \
          "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
        printf '  %s%s%s\n' "$C_WARN" \
          "Build + cài XONG. iOS CHẶN mở app vì developer chưa được tin cậy." "$C_END"
        printf '\n'
        printf '  %s\n' "Làm trên iPhone (một lần duy nhất):"
        printf '  %s\n' "  1. Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị"
        printf '  %s\n' "  2. Chọn Apple ID của Sếp (Apple Development: ...)"
        printf '  %s\n' "  3. Bấm Tin cậy → Tin cậy"
        printf '  %s\n' "  4. Mở lại app portalapp trên màn hình chính"
        printf '\n'
        printf '  %s\n' "App ĐÃ CÀI sẵn trên máy — không cần build lại."
        return 0
      fi

      # Không nhận diện được — vẫn coi là lỗi thật, không đoán bừa.
      printf '%s [watch] macOS: build + cài XONG nhưng launch lỗi KHÔNG rõ nguyên nhân\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
      printf '  %s%s%s\n' "$C_WARN" \
        "Build + cài XONG nhưng mở app lỗi. Xem: tail -50 ${LOG_DIR}/watch.log" "$C_END"
      return 0
    fi

    printf '%s [watch] macOS: build + cài THÀNH CÔNG\n' \
      "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
    return 0
  fi

  printf '%s [watch] macOS: build THẤT BẠI (exit=%s) — xem log\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" "$exit_code" >>"${LOG_DIR}/watch.log"
  return 1
}

# Linux: khởi động lại service Metro (systemd) để phục vụ Expo Go.
watch_restart_linux() {
  local stamp
  stamp="$(date '+%Y-%m-%d %H:%M:%S')"

  printf '%s [watch] Linux: restart service Metro\n' "$stamp" >>"${LOG_DIR}/watch.log"

  if [ ! -f "$UNIT_FILE" ]; then
    printf '%s [watch] Linux: service chưa cài — chạy ./dev.sh start trước\n' "$stamp" \
      >>"${LOG_DIR}/watch.log"
    return 1
  fi

  if systemctl restart "${SERVICE_NAME}.service" >/dev/null 2>&1; then
    printf '%s [watch] Linux: restart xong, chờ tunnel mới\n' \
      "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
    return 0
  fi

  printf '%s [watch] Linux: restart THẤT BẠI\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" >>"${LOG_DIR}/watch.log"
  return 1
}

# Xử lý một lần có commit mới: pull rồi làm việc theo OS.
watch_apply_update() {
  info "Đang pull code mới từ GitHub..."

  # Pull ĐÚNG branch theo dõi, không phụ thuộc upstream của branch hiện tại:
  # trên máy Mac/Linux có thể đang đứng ở branch khác hoặc branch chưa có
  # upstream → `git pull` trần sẽ báo lỗi thay vì kéo code mới.
  local pull_output
  if ! pull_output="$(
        cd "$PROJECT_DIR" \
          && git fetch origin "$WATCH_BRANCH" 2>&1 \
          && git merge --ff-only "origin/${WATCH_BRANCH}" 2>&1
      )"; then
    warn "Pull thất bại:"
    printf '%s\n' "$pull_output" | tail -3 | while IFS= read -r line; do dim "  $line"; done
    warn "Bỏ qua lần này — không build với code cũ."
    return 1
  fi
  printf '%s\n' "$pull_output" | tail -3 | while IFS= read -r line; do dim "  $line"; done
  ok "Pull xong."

  case "$(uname -s)" in
    Darwin)
      info "macOS — build Release và cài lên iPhone (mất vài phút)..."
      if watch_build_macos; then
        ok "Đã cài app mới lên iPhone."
        dim "Log: ${LOG_DIR}/watch.log"
        return 0
      fi
      err "Build thất bại. Xem: tail -50 ${LOG_DIR}/watch.log"
      # Trả lỗi để nơi gọi biết app TRÊN MÁY chưa được cập nhật.
      return 1
      ;;
    Linux)
      info "Linux — restart Metro để Expo Go nhận code mới..."
      if watch_restart_linux; then
        ok "Đã restart. Chờ tunnel mới rồi mở lại app trong Expo Go."
        dim "Tunnel URL mới: ./dev.sh status"
        return 0
      fi
      err "Restart thất bại. Xem: systemctl status ${SERVICE_NAME}"
      return 1
      ;;
    *)
      warn "Hệ điều hành không xác định ($(uname -s)) — chỉ pull code, không build/restart."
      return 1
      ;;
  esac
}

cmd_watch() {
  local interval="${1:-$WATCH_INTERVAL}"
  local last_remote current_remote

  require_project

  if ! command -v git >/dev/null 2>&1; then
    err "Cần git để theo dõi GitHub."
    exit 1
  fi

  mkdir -p "$LOG_DIR"

  local os_name
  case "$(uname -s)" in
    Darwin) os_name='macOS → build Release, cài lên iPhone' ;;
    Linux)  os_name='Linux → restart Metro, phục vụ Expo Go' ;;
    *)      os_name="$(uname -s) → chỉ pull code" ;;
  esac

  info "Theo dõi GitHub: origin/${WATCH_BRANCH}"
  info "Hành vi máy này : ${os_name}"
  info "Chu kỳ kiểm tra : ${interval}s"
  info "Log             : ${LOG_DIR}/watch.log"
  echo

  last_remote="$(remote_head)"

  if [ -z "$last_remote" ]; then
    err "Không đọc được commit trên GitHub (origin/${WATCH_BRANCH})."
    err "Kiểm tra mạng và quyền truy cập repo."
    exit 1
  fi

  local cur_local
  cur_local="$(local_head)"

  # ── macOS: LUÔN build + cài iPhone TRƯỚC, xong mới watch ────────────────
  #
  # Trước đây chỉ build khi local lệch remote. Nếu máy đã ở commit mới nhất
  # thì vào watch luôn → iPhone KHÔNG có app. Yêu cầu của Sếp: build xong,
  # cài lên iPhone xong, rồi mới watch.
  if is_macos; then
    if [ "$last_remote" != "$cur_local" ]; then
      warn "Máy này đang ở commit cũ (${cur_local:0:8}), GitHub có ${last_remote:0:8}."
      info "Bước 1/2: pull code mới..."
      if ! watch_apply_update; then
        err "Pull thất bại — dừng, không vào watch."
        exit 1
      fi
      # watch_apply_update đã build + cài trên macOS → xong bước 2
      last_remote="$(remote_head)"
      echo
      ok "Đã build và cài app lên iPhone. Bắt đầu watch."
    else
      dim "Code đã ở commit mới nhất: ${cur_local:0:8}"

      # Chưa chắc iPhone đã có app → build lần đầu là bắt buộc.
      info "Bước 1/1: build Release và cài lên iPhone (bắt buộc trước khi watch)..."
      if ! watch_build_macos; then
        err "Build/cài thất bại — KHÔNG vào watch."
        err "Xem log: tail -50 ${LOG_DIR}/watch.log"
        err "Hoặc chạy riêng: npx expo run:ios --device --configuration Release"
        exit 1
      fi
      ok "Đã cài app lên iPhone. Bắt đầu watch."
    fi

    echo
    info "Đang chờ commit mới trên GitHub (Ctrl-C để dừng)..."
    echo

    trap 'echo; info "Đã dừng watch."; exit 0' INT TERM

    while true; do
      sleep "$interval"

      current_remote="$(remote_head)"
      if [ -z "$current_remote" ] || [ "$current_remote" = "$last_remote" ]; then
        continue
      fi

      last_remote="$current_remote"

      echo
      ok "GitHub có commit mới: ${current_remote:0:8} — $(date '+%H:%M:%S')"
      printf '%s [watch] commit mới trên GitHub: %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" "$current_remote" >>"${LOG_DIR}/watch.log"

      watch_apply_update

      echo
      info "Tiếp tục chờ commit mới (Ctrl-C để dừng)..."
    done
  fi

  # ── Linux: giữ hành vi cũ ──────────────────────────────────────────────
  if [ "$last_remote" != "$cur_local" ]; then
    warn "Máy này đang ở commit cũ (${cur_local:0:8}), GitHub có ${last_remote:0:8}."
    info "Áp dụng ngay lần đầu..."
    watch_apply_update
    last_remote="$(remote_head)"
  else
    dim "Đã ở commit mới nhất: ${cur_local:0:8}"
  fi

  info "Đang chờ commit mới trên GitHub (Ctrl-C để dừng)..."
  echo

  trap 'echo; info "Đã dừng watch."; exit 0' INT TERM

  while true; do
    sleep "$interval"

    current_remote="$(remote_head)"
    if [ -z "$current_remote" ] || [ "$current_remote" = "$last_remote" ]; then
      continue
    fi

    last_remote="$current_remote"

    echo
    ok "GitHub có commit mới: ${current_remote:0:8} — $(date '+%H:%M:%S')"
    printf '%s [watch] commit mới trên GitHub: %s\n' \
      "$(date '+%Y-%m-%d %H:%M:%S')" "$current_remote" >>"${LOG_DIR}/watch.log"

    watch_apply_update

    echo
    info "Tiếp tục chờ commit mới (Ctrl-C để dừng)..."
  done
}

# ─── Hành động ───────────────────────────────────────────────────────────────

cmd_start() {
  local mode="${1:-tunnel}"
  require_root "$@"
  require_systemd
  require_project

  install_deps

  # macOS: KHÔNG chạy Metro/tunnel. Sếp build thành app cài lên iPhone.
  # `start` = vào chế độ watch: theo dõi GitHub, pull, build Release, cài máy.
  if is_macos; then
    info "macOS: chuyển sang chế độ watch (build Release + cài iPhone)."
    dim "Dừng bằng Ctrl-C."
    echo
    cmd_watch "${WATCH_INTERVAL}"
    return $?
  fi

  write_unit "$mode"

  info "Đang bật service ${SERVICE_NAME}..."
  systemctl enable --now "${SERVICE_NAME}.service" >/dev/null 2>&1 || {
    err "Không bật được service. Xem log:"
    systemctl status "${SERVICE_NAME}.service" --no-pager -l | tail -20
    exit 1
  }

  # Chờ Expo lấy tunnel URL (tối đa 90s)
  info "Chờ Metro sẵn sàng..."
  local url=''
  for _ in $(seq 1 90); do
    url="$(current_tunnel_url)"
    if [ -n "$url" ]; then
      break
    fi
    sleep 1
  done

  ok "Service đã bật."

  # Bật healthcheck tự phục hồi tunnel (trừ khi bị tắt bằng HEALTHCHECK=0)
  # macOS đã return sớm ở trên (chuyển sang watch), nên nhánh này chỉ chạy Linux.
  if [ "${HEALTHCHECK:-1}" != "0" ]; then
    if write_healthcheck_timer "$HEALTH_INTERVAL"; then
      info "Healthcheck: mỗi ${HEALTH_INTERVAL}s, log ${LOG_DIR}/healthcheck.log"
    else
      warn "Service vẫn chạy, nhưng KHÔNG có healthcheck tự phục hồi tunnel."
    fi
  fi

  echo
  if [ -n "$url" ]; then
    info "Tunnel URL:"
    printf '  %s%s%s\n' "$C_OK" "$url" "$C_END"
    info "Mở trên iPhone: thay https:// bằng exps://"
    printf '  %sexps://%s%s\n' "$C_OK" "${url#https://}" "$C_END"
  else
    warn "Chưa thấy tunnel URL sau 90s. Xem log để biết chi tiết:"
    dim "  ./dev.sh logs"
  fi
  echo
  dim "Log: ${LOG_DIR}/expo.log"
  dim "Trạng thái: systemctl status ${SERVICE_NAME}"
}

cmd_stop() {
  require_root "$@"
  require_systemd

  # macOS: không có service thường trú — `start` chạy watch ở foreground,
  # Ctrl-C là dừng. KHÔNG kill process theo port: có thể giết process của
  # project khác hoặc máy khác (đã từng tự kill service Linux khi test).
  if is_macos; then
    ok "macOS: không có service nền để tắt."
    dim "Nếu đang chạy ./dev.sh start (watch) thì bấm Ctrl-C ở terminal đó."
    if [ -f "$(real_home)/Library/LaunchAgents/com.diepxuan.portalapp.expo.plist" ]; then
      warn "Còn plist cũ từ phiên bản trước:"
      dim "  rm ~/Library/LaunchAgents/com.diepxuan.portalapp.expo.plist"
      dim "  launchctl bootout gui/\$(id -u)/com.diepxuan.portalapp.expo"
    fi
    return 0
  fi

  if [ ! -f "$UNIT_FILE" ]; then
    warn "Service chưa được cài — không có gì để tắt."
    # vẫn dọn phần còn sót nếu có
  else
    info "Đang tắt service ${SERVICE_NAME}..."
    systemctl disable --now "${SERVICE_NAME}.service" >/dev/null 2>&1 || true
    rm -f "$UNIT_FILE"
    systemctl daemon-reload
    systemctl reset-failed "${SERVICE_NAME}.service" >/dev/null 2>&1 || true
    ok "Đã tắt và xoá unit file."
  fi

  # Tắt healthcheck timer trước khi dọn service
  if [ -f "/etc/systemd/system/${HEALTH_SERVICE}.timer" ]; then
    info "Đang tắt healthcheck timer..."
    systemctl disable --now "${HEALTH_SERVICE}.timer" >/dev/null 2>&1 || true
    rm -f "/etc/systemd/system/${HEALTH_SERVICE}.timer" "/etc/systemd/system/${HEALTH_SERVICE}.service"
    systemctl daemon-reload
    ok "Đã tắt và xoá healthcheck timer."
  fi

  # Dọn process còn sót giữ port (nếu systemd kill chưa sạch)
  local pid
  pid="$(ss -tlnp 2>/dev/null | grep ":${PORT} " | grep -oE 'pid=[0-9]+' | head -1 | cut -d= -f2 || true)"
  if [ -n "${pid:-}" ]; then
    info "Còn process giữ port ${PORT} (pid ${pid}) — đang dừng..."
    kill "$pid" 2>/dev/null || true
    sleep 2
    kill -9 "$pid" 2>/dev/null || true
  fi

  rm -f /root/.expo/env
  ok "Đã dọn sạch."
}

cmd_restart() {
  require_root "$@"
  require_systemd

  # macOS: `start` chạy watch ở foreground, không có service để restart.
  # "Restart" trên macOS = build lại Release và cài đè lên iPhone.
  if is_macos; then
    info "macOS: build lại Release và cài lên iPhone..."
    if watch_build_macos; then
      ok "Đã cài app mới lên iPhone."
    else
      err "Build thất bại. Xem: tail -50 ${LOG_DIR}/watch.log"
      exit 1
    fi
    return 0
  fi

  if [ ! -f "$UNIT_FILE" ]; then
    err "Service chưa được cài. Chạy trước: ./dev.sh start"
    exit 1
  fi

  info "Đang restart ${SERVICE_NAME}..."
  systemctl restart "${SERVICE_NAME}.service"
  ok "Đã restart."
  echo
  dim "Log: ./dev.sh logs"
}

cmd_status() {
  require_systemd

  # macOS: không có service thường trú — báo trạng thái build + app trên máy.
  if is_macos; then
    info "macOS: chế độ build app (không chạy Metro/tunnel)."
    echo
    local iphone
    iphone="$(detect_iphone_udid)"
    if [ -n "$iphone" ]; then
      ok "iPhone đang cắm: $iphone"
    else
      warn "Không thấy iPhone nào — cắm cáp rồi chạy lại."
    fi
    local stale_plist="$(real_home)/Library/LaunchAgents/com.diepxuan.portalapp.expo.plist"
    if [ -f "$stale_plist" ]; then
      info "Plist cũ còn sót: $stale_plist (không dùng nữa, xoá được)"
    fi
    echo
    dim "Build lại + cài: ./dev.sh restart"
    dim "Watch tự động   : ./dev.sh start"
    return 0
  fi

  if [ ! -f "$UNIT_FILE" ]; then
    warn "Service chưa được cài."
    return 0
  fi

  systemctl status "${SERVICE_NAME}.service" --no-pager -l || true
  echo
  local url
  url="$(current_tunnel_url)"
  if [ -n "$url" ]; then
    info "Tunnel URL gần nhất:"
    printf '  exps://%s\n' "${url#https://}"
  fi
}

cmd_logs() {
  if [ -f "${LOG_DIR}/expo.log" ]; then
    tail -f "${LOG_DIR}/expo.log"
  else
    err "Chưa có log tại ${LOG_DIR}/expo.log"
    exit 1
  fi
}

usage() {
  cat <<EOF
dev.sh — Linux: service Metro cho Expo Go · macOS: build app cài iPhone

  ./dev.sh start [--lan]   Linux: bật service Metro. macOS: build+cài iPhone rồi watch.
  ./dev.sh stop            Tắt + xoá service, dọn process còn sót.
  ./dev.sh restart         Chỉ restart service (không cài lại, không xoá).
  ./dev.sh status          Xem trạng thái + tunnel URL.
  ./dev.sh logs            Theo dõi log trực tiếp.
  ./dev.sh healthcheck [giây]  Bật kiểm tra tunnel định kỳ (mặc định 60s).
  ./dev.sh watch [giây]    macOS: build+cài TRƯỚC, xong mới watch. Linux: restart Metro.

Biến môi trường:
  EXPO_PORT        cổng Metro (mặc định 8081)
  HEALTH_INTERVAL  chu kỳ healthcheck, giây (mặc định 60)
  HEALTHCHECK=0    không bật healthcheck khi start
  WATCH_INTERVAL   chu kỳ kiểm tra GitHub, giây (mặc định 60)
  WATCH_BRANCH     nhánh theo dõi (mặc định main)
  IOS_DEVICE       iPhone để cài (tên hoặc UDID); trống = tự phát hiện

Linux:   systemd unit ${SERVICE_NAME}.service (cần root)
macOS:   không có service — "start" = watch (build Release + cài iPhone)
Log:     ${LOG_DIR}/expo.log
Health:  ${LOG_DIR}/healthcheck.log
Watch:   ${LOG_DIR}/watch.log
EOF
}

# ─── Điều hướng ──────────────────────────────────────────────────────────────

case "${1:-}" in
  start)
    shift
    mode="tunnel"
    if [ "${1:-}" = "--lan" ]; then
      mode="lan"
    elif [ "${1:-}" = "--tunnel" ]; then
      mode="tunnel"
    fi
    cmd_start "$mode"
    ;;
  stop)    shift; cmd_stop "$@" ;;
  restart) shift; cmd_restart "$@" ;;
  status)  cmd_status ;;
  logs)    cmd_logs ;;
  healthcheck)
    shift
    cmd_healthcheck "$@"
    ;;
  watch)
    shift
    cmd_watch "$@"
    ;;
  *)       usage; exit 1 ;;
esac
