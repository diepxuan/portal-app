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
# Service chạy bằng systemd, tên: portal-app-expo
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
PROJECT_DIR="/data/portal-app"
UNIT_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
PORT="${EXPO_PORT:-8081}"
LOG_DIR="/var/log/${SERVICE_NAME}"

# Chu kỳ healthcheck tunnel (giây). Đổi bằng: HEALTH_INTERVAL=120 ./dev.sh healthcheck
HEALTH_INTERVAL="${HEALTH_INTERVAL:-60}"

# node cài qua nvm — systemd không đọc ~/.bashrc nên phải trỏ tuyệt đối.
NODE_BIN_DIR="$(dirname "$(command -v node)")"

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

require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    err "Cần chạy bằng root (systemd unit nằm trong /etc/systemd/system)."
    err "Thử: sudo $0 $*"
    exit 1
  fi
}

require_systemd() {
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
  if [ -f "$HOME/.expo/token" ]; then
    ok "Đã có Expo token tại ~/.expo/token."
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

  since_epoch="$(date -d "$(systemctl show -p ActiveEnterTimestamp --value "${SERVICE_NAME}.service" 2>/dev/null)" +%s 2>/dev/null || echo 0)"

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

# ─── Hành động ───────────────────────────────────────────────────────────────

cmd_start() {
  local mode="${1:-tunnel}"
  require_root "$@"
  require_systemd
  require_project

  install_deps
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
dev.sh — quản lý Expo dev server của portal-app (systemd)

  ./dev.sh start [--lan]   Cài (nếu cần) + bật service. Mặc định tunnel.
  ./dev.sh stop            Tắt + xoá service, dọn process còn sót.
  ./dev.sh restart         Chỉ restart service (không cài lại, không xoá).
  ./dev.sh status          Xem trạng thái + tunnel URL.
  ./dev.sh logs            Theo dõi log trực tiếp.
  ./dev.sh healthcheck [giây]  Bật kiểm tra tunnel định kỳ (mặc định 60s).

Biến môi trường:
  EXPO_PORT        cổng Metro (mặc định 8081)
  HEALTH_INTERVAL  chu kỳ healthcheck, giây (mặc định 60)
  HEALTHCHECK=0    không bật healthcheck khi start

Service: ${SERVICE_NAME}.service
Log:     ${LOG_DIR}/expo.log
Health:  ${LOG_DIR}/healthcheck.log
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
  *)       usage; exit 1 ;;
esac
