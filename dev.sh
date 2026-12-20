#!/usr/bin/env bash
#
# dev.sh — build + chạy app iOS (SwiftUI, KHÔNG Expo).
#
#   ./dev.sh           WATCH (mặc định, không cần tham số):
#                        theo dõi GitHub → pull → build → cài → chạy → ghi log
#   ./dev.sh run       build + cài + chạy MỘT lần (máy thật nếu đang cắm,
#                      không thì giả lập)
#   ./dev.sh build     chỉ build, không cài
#   ./dev.sh start     giống watch
#   ./dev.sh status    xem máy/giả lập đang có + trạng thái log
#   ./dev.sh logs      theo dõi log của lần build gần nhất
#   ./dev.sh generate  sinh lại portalapp.xcodeproj từ project.yml
#
# Vì sao KHÔNG còn Metro/tunnel/systemd:
#   App SwiftUI là app native — không có JS bundle, không cần dev server.
#   Không cần Expo Go, không cần `--tunnel`.
#
# Log: ghi vào `<project>/logs/` (đã có trong .gitignore).
#   build-<thời-gian>.log    ghi chú của script + toàn bộ output xcodebuild
#   runtime-<thời-gian>.log  log của app khi chạy trên giả lập
#   latest.log               bản mới nhất, tiện `tail -f`
#
# Log sang máy khác để Bột đọc từ xa:
#   LOG_PUSH_HOST=root@openclaw ./dev.sh
#   Đẩy CẢ khi build lỗi (lỗi mới là lúc cần log nhất). Mất mạng: bỏ qua,
#   KHÔNG chặn build, KHÔNG làm chết watch.
#
# Watch: build/lỗi KHÔNG làm chết vòng lặp — chỉ báo rồi chờ commit kế tiếp.
# Ngoại lệ: `git pull` thất bại (file local chưa commit) → bỏ qua commit đó.
#
# TỰ CHẠY LẠI khi dev.sh được cập nhật:
#   `git pull` sửa chính dev.sh → script exec lại chính nó với lời gọi gốc
#   (`./dev.sh` ra `./dev.sh`, `./dev.sh status` ra `./dev.sh status`) và
#   nguyên môi trường (LOG_PUSH_HOST, WATCH_BRANCH, IOS_DEVICE...).
#   Vì tiến trình đang chạy vẫn giữ code cũ trong bộ nhớ của bash.
#   Mỗi lần tự chạy lại ghi 1 dòng vào logs/restarts.log.
#
set -euo pipefail

# ─── Giữ nguyên lời gọi gốc để TỰ CHẠY LẠI ───────────────────────────────────
#
# Phải ghi TRƯỚC khi dispatcher `shift` tham số và trước khi `set --` chen
# mặc định — nếu không, lúc re-exec sẽ mất yêu cầu ban đầu (vd `./dev.sh
# status` chạy lại thành `watch`).
#
# Vì sao cần: `git pull` có thể cập nhật CHÍNH dev.sh. Tiến trình đang chạy
# vẫn là code cũ (bash đã nạp script vào bộ nhớ) → phải exec lại để dùng
# script mới, kèm nguyên môi trường (LOG_PUSH_HOST, WATCH_BRANCH...) và lời
# gọi gốc.
SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ORIGINAL_ARGS=("$@")

# ─── Cấu hình ────────────────────────────────────────────────────────────────

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

SCHEME="portalapp"
PROJECT_FILE="${PROJECT_DIR}/portalapp.xcodeproj"

# Thư mục log — LUÔN trong project, không dùng /var/log: log phải nằm cạnh code
# để đọc được, và để push đi nơi khác.
LOG_DIR="${PROJECT_DIR}/logs"

# Chu kỳ kiểm tra GitHub khi watch (giây).
WATCH_INTERVAL="${WATCH_INTERVAL:-60}"
WATCH_BRANCH="${WATCH_BRANCH:-main}"

# Chỉ định thiết bị bằng tay (tên hoặc UDID). Trống = tự phát hiện.
IOS_DEVICE="${IOS_DEVICE:-}"
# Chỉ định giả lập bằng tay. Trống = tự chọn.
IOS_SIMULATOR="${IOS_SIMULATOR:-}"

# Máy nhận log (tuỳ chọn). Trống = không đẩy.
LOG_PUSH_HOST="${LOG_PUSH_HOST:-}"

# ─── Màu / tiện ích in ───────────────────────────────────────────────────────

# $'...' (ANSI-C quoting): phải là ký tự escape THẬT, vì các hàm in dùng
# printf '%s' — printf chỉ hiểu \033 khi nằm trong chuỗi của định dạng,
# không hiểu trong tham số %s. Thiếu $'' thì màn hình in ra chữ "\033[31m".
if [ -t 1 ]; then
  C_OK=$'\033[32m'; C_WARN=$'\033[33m'; C_ERR=$'\033[31m'
  C_DIM=$'\033[2m'; C_END=$'\033[0m'
else
  C_OK=''; C_WARN=''; C_ERR=''; C_DIM=''; C_END=''
fi

info() { printf '%s\n' "$*"; }
ok()   { printf '%s%s%s\n' "$C_OK" "$*" "$C_END"; }
warn() { printf '%s%s%s\n' "$C_WARN" "$*" "$C_END"; }
# Ghi lỗi ra stderr VÀ vào log build (nếu đã có).
# Vì sao: có những lỗi do SCRIPT tự phát hiện rồi dừng (thiếu Development
# Team, không có thiết bị) — xcodebuild không hề chạy nên log CŨ RỖNG, Sếp
# mở log không thấy nguyên nhân. Ghi lỗi vào log để log luôn có nội dung.
err()  {
  printf '%s%s%s\n' "$C_ERR" "$*" "$C_END" >&2
  if [ -n "${BUILD_LOG:-}" ] && [ -f "$BUILD_LOG" ]; then
    # `|| true`: ghi log hỏng (đĩa đầy, quyền) KHÔNG được giết script dưới `set -e`.
    printf '[%s] LỖI: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" \
      >>"$BUILD_LOG" 2>/dev/null || true
  fi
}
dim()  { printf '%s%s%s\n' "$C_DIM" "$*" "$C_END"; }

require_macos() {
  if [ "$(uname -s)" != 'Darwin' ]; then
    err "Script này chỉ chạy trên macOS (máy có Xcode)."
    exit 1
  fi
}

require_xcode() {
  if ! command -v xcodebuild >/dev/null 2>&1; then
    err "Không có xcodebuild — chưa cài Xcode."
    err "Cài Xcode từ App Store rồi chạy lại."
    exit 1
  fi

  if ! xcode-select -p >/dev/null 2>&1; then
    err "Chưa chọn Xcode command line tools."
    err "Chạy: sudo xcode-select -s /Applications/Xcode.app"
    exit 1
  fi
}

# ─── Log ─────────────────────────────────────────────────────────────────────

STAMP="$(date '+%Y%m%d-%H%M%S')"
BUILD_LOG=""
RUNTIME_LOG=""

start_log() {
  mkdir -p "$LOG_DIR"
  BUILD_LOG="${LOG_DIR}/build-${STAMP}.log"
  ln -sf "${BUILD_LOG##*/}" "${LOG_DIR}/latest.log"
  : >"$BUILD_LOG"
}

# Ghi một dòng có dấu thời gian vào log.
log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >>"$BUILD_LOG"
}

# Đẩy log sang máy khác (nếu có LOG_PUSH_HOST). KHÔNG chặn build khi lỗi.
push_logs() {
  [ -z "$LOG_PUSH_HOST" ] && return 0
  [ -z "$BUILD_LOG" ] && return 0

  local ssh_opts=(-o ConnectTimeout=8 -o BatchMode=yes)

  # Tạo thư mục đích nếu chưa có (1 lần, lỗi thì bỏ qua).
  ssh "${ssh_opts[@]}" "$LOG_PUSH_HOST" \
    "mkdir -p /data/portal-app/logs" >/dev/null 2>&1 || true

  local -a files=("$BUILD_LOG")
  [ -n "$RUNTIME_LOG" ] && [ -f "$RUNTIME_LOG" ] && files+=("$RUNTIME_LOG")

  if scp -q "${ssh_opts[@]}" "${files[@]}" \
    "${LOG_PUSH_HOST}:/data/portal-app/logs/" 2>/dev/null; then
    dim "Đã đẩy log sang ${LOG_PUSH_HOST} (${#files[@]} file)"
  else
    warn "Không đẩy được log sang ${LOG_PUSH_HOST} (bỏ qua)."
  fi
  return 0
}

# ─── Xcode project ───────────────────────────────────────────────────────────

# Sinh `portalapp.xcodeproj` từ `project.yml` nếu chưa có hoặc project.yml mới hơn.
ensure_project() {
  if [ -f "$PROJECT_FILE/project.pbxproj" ] \
     && [ "$PROJECT_FILE/project.pbxproj" -nt "project.yml" ]; then
    return 0
  fi

  if ! command -v xcodegen >/dev/null 2>&1; then
    # Sếp chỉ cần chạy ./dev.sh — không bắt cài tay.
    if command -v brew >/dev/null 2>&1; then
      info "Chưa có XcodeGen — đang cài bằng Homebrew (một lần, hơi lâu)..."
      if ! brew install xcodegen; then
        err "Cài XcodeGen THẤT BẠI."
        err "Cài tay: brew install xcodegen"
        return 1
      fi
      ok "Đã cài XcodeGen."
    else
      err "Cần XcodeGen để sinh project từ project.yml, nhưng máy không có brew."
      err "Cài Homebrew: https://brew.sh — rồi chạy lại ./dev.sh"
      return 1
    fi
  fi

  info "Sinh project từ project.yml..."
  if ! xcodegen generate >/dev/null; then
    err "xcodegen generate THẤT BẠI — xem thông báo phía trên."
    return 1
  fi
  ok "Đã sinh portalapp.xcodeproj"
}

# Bundle id — đọc từ project.yml (không hardcode trong script).
app_bundle_id() {
  if [ -f "${PROJECT_DIR}/project.yml" ]; then
    grep -E 'PRODUCT_BUNDLE_IDENTIFIER:' "${PROJECT_DIR}/project.yml" \
      | head -1 | sed -E 's/.*PRODUCT_BUNDLE_IDENTIFIER:[[:space:]]*//' | tr -d '"' || true
  fi
}

# Development Team để ký code — ưu tiên:
#   1. biến IOS_TEAM_ID (Sếp chỉ định)
#   2. project.pbxproj (Xcode đã chọn team)
#   3. chứng chỉ ký đang có trên máy: "Apple Development: Tên (TEAMID)"
#
# Vì sao phải có đường 3: `project.yml` đặt DEVELOPMENT_TEAM: "" và
# `ensure_project` sinh lại pbxproj mỗi khi project.yml đổi → team Sếp chọn
# trong Xcode bị ghi đè, đọc pbxproj luôn ra rỗng → build máy thật thất bại.
detect_team_id() {
  if [ -n "${IOS_TEAM_ID:-}" ]; then
    printf '%s' "$IOS_TEAM_ID"
    return 0
  fi

  local pbx="${PROJECT_FILE}/project.pbxproj"
  if [ -f "$pbx" ]; then
    local from_pbx
    # `DEVELOPMENT_TEAM = ABCDE12345;` — lấy giá trị khác rỗng đầu tiên.
    # Chưa chọn team là bình thường → không được để grep fail giết script.
    from_pbx="$(grep -oE 'DEVELOPMENT_TEAM = [A-Z0-9]+' "$pbx" 2>/dev/null \
      | head -1 | awk '{print $3}' || true)"
    if [ -n "$from_pbx" ]; then
      printf '%s' "$from_pbx"
      return 0
    fi
  fi

  # Team ID nằm trong ngoặc cuối tên chứng chỉ: "Apple Development: ... (ABCDE12345)".
  if command -v security >/dev/null 2>&1; then
    security find-identity -v -p codesigning 2>/dev/null \
      | grep -oE '\([A-Z0-9]{10}\)' \
      | head -1 | tr -d '()' || true
  fi
  return 0
}

# ─── Thiết bị ────────────────────────────────────────────────────────────────

# Mẫu UDID — HAI định dạng khác nhau:
#   máy thật (devicectl) : 00008110-000A12345678901E          = 8-16
#   giả lập (simctl)     : D4A1B2C3-1234-4F5E-8A9B-0C1D2E3F4A5B = 8-4-4-4-12 (UUID)
# Chỉ dùng 8-16 thì KHÔNG khớp giả lập → không cắm iPhone là không chạy được
# giả lập nữa ("Không có iPhone thật và không có giả lập nào").
UDID_RE='[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}|[0-9A-F]{8}-[0-9A-F]{16}'


# UDID của iPhone ĐANG CẮM CÁP USB (rỗng nếu không cắm máy).
detect_iphone_udid() {
  command -v xcrun >/dev/null 2>&1 || return 0

  if [ -n "$IOS_DEVICE" ]; then
    printf '%s' "$IOS_DEVICE"
    return 0
  fi

  # CHỈ lấy máy CẮM CÁP: `transportType == "wired"`.
  #
  # `xcrun devicectl list devices` nhớ MỌI máy từng ghép với Mac này, kể cả
  # máy KHÔNG cắm: máy đã ghép và đang cùng mạng hiện State
  # "available (paired)" với `transportType = localNetwork`; máy đã ghép
  # nhưng vắng mặt hiện "unavailable". Lọc `grep -vi unavailable` KHÔNG đủ —
  # đó là lỗi Sếp gặp: không cắm máy mà script vẫn chọn máy thật rồi đòi ký
  # code.
  #
  # Trường `connectionProperties.transportType` là tín hiệu phân biệt:
  # `wired` = cắm USB, `localNetwork` = chỉ thấy qua mạng, vắng = máy cũ
  # trong bộ nhớ. (Cùng cách các dự án khác phân loại: apollo-run coi
  # `transportType !== 'wired'` là "phải cắm cáp"; gstack ghi transport chỉ
  # có `wired` với máy USB, rỗng với máy cũ.)
  #
  # Dùng JSON output (giao diện chính thức cho script — help devicectl ghi rõ
  # "JSON output ... is the ONLY supported interface for scripts") rồi python3
  # đọc đúng field, thay vì đoán cột của output dạng bảng. Lấy
  # `hardwareProperties.udid` (UDID phần cứng) vì `identifier` là UUID nội bộ
  # của CoreDevice, không phải UDID mà `xcodebuild -destination id=` cần.
  # macOS chỉ có python3 khi đã cài Xcode Command Line Tools. Máy có Xcode
  # (điều kiện đã kiểm ở require_xcode) thì có python3. Thiếu thì trả rỗng
  # để dùng giả lập — không làm chết watch.
  command -v python3 >/dev/null 2>&1 || return 0

  local json_file udid
  json_file="$(mktemp -t devicectl-list 2>/dev/null || echo "/tmp/devicectl-list-$$.json")"
  xcrun devicectl list devices --json-output "$json_file" >/dev/null 2>&1 || true

  udid="$(python3 - "$json_file" <<'PY' 2>/dev/null || true
import json, sys

try:
    data = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)

for device in (data.get("result") or {}).get("devices") or []:
    hardware = device.get("hardwareProperties") or {}
    if hardware.get("reality") == "simulated" or device.get("visibilityClass") == "simulators":
        continue
    connection = device.get("connectionProperties") or {}
    if connection.get("transportType") != "wired":
        continue
    udid = hardware.get("udid") or device.get("identifier") or ""
    if udid:
        print(udid)
        break
PY
)"
  rm -f "$json_file" 2>/dev/null || true
  printf '%s' "$udid"
}

# Có iPhone đã ghép nhưng KHÔNG cắm cáp? (để báo cho Sếp biết vì sao script
# chọn giả lập thay vì máy thật)
has_paired_iphone() {
  command -v xcrun >/dev/null 2>&1 || return 1

  command -v python3 >/dev/null 2>&1 || return 1

  local json_file has
  json_file="$(mktemp -t devicectl-list 2>/dev/null || echo "/tmp/devicectl-list-$$.json")"
  xcrun devicectl list devices --json-output "$json_file" >/dev/null 2>&1 || true

  has="$(python3 - "$json_file" <<'PY' 2>/dev/null || true
import json, sys

try:
    data = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)

found = False
for device in (data.get("result") or {}).get("devices") or []:
    hardware = device.get("hardwareProperties") or {}
    if hardware.get("reality") == "simulated" or device.get("visibilityClass") == "simulators":
        continue
    connection = device.get("connectionProperties") or {}
    if connection.get("transportType") == "wired":
        continue
    found = True
if found:
    print("1")
PY
)"
  rm -f "$json_file" 2>/dev/null || true
  [ "$has" = "1" ]
}

# UDID của giả lập đang bật, hoặc giả lập iPhone tốt nhất (rỗng nếu không có).
detect_simulator_udid() {
  command -v xcrun >/dev/null 2>&1 || return 0

  if [ -n "$IOS_SIMULATOR" ]; then
    printf '%s' "$IOS_SIMULATOR"
    return 0
  fi

  local booted
  booted="$(xcrun simctl list devices booted 2>/dev/null \
    | grep -i iphone \
    | grep -oE "$UDID_RE" \
    | head -1 || true)"

  if [ -n "$booted" ]; then
    printf '%s' "$booted"
    return 0
  fi

  # Chưa bật cái nào → lấy iPhone giả lập "available" đầu tiên.
  xcrun simctl list devices available 2>/dev/null \
    | grep -iE 'iphone' \
    | grep -oE "$UDID_RE" \
    | head -1 || true
}

# Mở app trên iPhone đã cài. Trả 0 nếu mở được (máy không khoá).
launch_app_on_device() {
  local device="$1" bundle="$2"

  command -v xcrun >/dev/null 2>&1 || return 1

  xcrun devicectl device process launch \
    --terminate-existing \
    --device "$device" \
    "$bundle" >/dev/null 2>&1
}

# Máy thật đang khoá màn hình? `devicectl device info lockState` trả
# `result.passcodeRequired` (true = cần mở khoá) và `result.unlockedSinceBoot`.
# JSON output là giao diện chính thức cho script (help devicectl ghi rõ), nên
# đọc bằng python3 thay vì grep chữ của bảng.
#
# Trả: 0 = đã mở khoá, 1 = đang khoá, 2 = không hỏi được (thiếu máy/python).
device_lock_state() {
  local device="$1"
  command -v xcrun >/dev/null 2>&1 || return 2
  command -v python3 >/dev/null 2>&1 || return 2

  local json_file state
  json_file="$(mktemp -t devicectl-lock 2>/dev/null || echo "/tmp/devicectl-lock-$$.json")"
  xcrun devicectl device info lockState --device "$device" \
    --quiet --json-output "$json_file" >/dev/null 2>&1 || true

  state="$(python3 - "$json_file" <<'PY' 2>/dev/null || true
import json, sys

try:
    data = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)

result = data.get("result") or {}
passcode = result.get("passcodeRequired")
if passcode is True:
    print("locked")
elif passcode is False:
    print("unlocked")
PY
)"
  rm -f "$json_file" 2>/dev/null || true

  case "$state" in
    unlocked) return 0 ;;
    locked)   return 1 ;;
    *)        return 2 ;;
  esac
}

# Chờ Sếp mở khoá màn hình iPhone trước khi build lên máy thật.
#
# Vì sao phải chờ TRƯỚC khi build: máy khoá thì xcodebuild không thấy
# destination khả dụng và chờ 60s rồi chết:
#   "Timed out waiting for all destinations matching the provided destination
#    specifier to become available ... error: iPhone needs to be unlocked to
#    enable development services Please unlock the device."
# (exit 70 — lỗi của Xcode chứ không phải lỗi code). Máy Sếp gặp lần chạy
# log build-20261220-100156.log.
wait_device_unlocked() {
  local device="$1" timeout="${2:-300}" waited=0 state=0

  device_lock_state "$device" || state=$?
  # 0 = đã mở khoá; 2 = KHÔNG hỏi được (thiếu python3/xcrun) → cứ thử build
  # như trước, không chặn 5 phút rồi bỏ. Chỉ chờ khi biết chắc máy ĐANG khoá.
  if [ "$state" -eq 0 ] || [ "$state" -eq 2 ]; then
    return 0
  fi

  echo
  printf '  %s%s%s\n' "$C_WARN" \
    "MỞ KHOÁ MÀN HÌNH IPHONE rồi để đó — em sẽ tự build khi máy mở khoá." "$C_END"

  while [ "$waited" -lt "$timeout" ]; do
    sleep 3
    waited=$((waited + 3))

    state=0
    device_lock_state "$device" || state=$?
    if [ "$state" -eq 0 ]; then
      ok "Máy đã mở khoá — bắt đầu build."
      return 0
    fi
    # Mất kết nối / không hỏi được nữa → dừng chờ, thử build để biết lỗi thật
    # thay vì treo hết timeout.
    if [ "$state" -eq 2 ]; then
      return 0
    fi

    if [ $((waited % 30)) -eq 0 ]; then
      printf '  %s\n' "vẫn chờ mở khoá... (${waited}s)"
    fi
  done

  warn "Hết ${timeout}s mà máy vẫn khoá."
  # Ghi vào log: lần này KHÔNG chạy xcodebuild, không ghi thì log 0 byte.
  log "Máy vẫn khoá sau ${timeout}s — không build lần này."
  return 1
}

# Chờ Sếp mở khoá iPhone rồi mở app. Tối đa $3 giây (mặc định 300).
wait_unlock_and_launch() {
  local device="$1" bundle="$2" timeout="${3:-300}"
  local waited=0

  if [ -z "$bundle" ]; then
    warn "Không đọc được bundle id — bỏ qua bước mở app."
    return 1
  fi

  echo
  printf '  %s%s%s\n' "$C_WARN" \
    "MỞ KHOÁ MÀN HÌNH IPHONE rồi để đó — em sẽ tự mở app khi máy mở." "$C_END"

  while [ "$waited" -lt "$timeout" ]; do
    sleep 3
    waited=$((waited + 3))

    if launch_app_on_device "$device" "$bundle"; then
      ok "Đã mở app trên iPhone."
      return 0
    fi

    if [ $((waited % 30)) -eq 0 ]; then
      printf '  %s\n' "vẫn chờ mở khoá... (${waited}s)"
    fi
  done

  warn "Hết ${timeout}s mà máy chưa mở khoá — app ĐÃ CÀI, Sếp mở tay trên máy."
  return 1
}

# ─── Build ───────────────────────────────────────────────────────────────────

# Build app.
#   $1 = destination (`platform=iOS,id=<UDID>` hoặc `platform=iOS Simulator,id=<UDID>`)
#   $2 = `device` | `simulator`
#
# KÝ CODE: giả lập TẮT (không cần), máy thật PHẢI BẬT — thiếu ký thì
# `devicectl install` từ chối ("invalid code signature").
build_app() {
  local destination="$1" kind="${2:-device}"
  local derived="${PROJECT_DIR}/build/DerivedData"
  local exit_code=0

  local -a signing
  if [ "$kind" = 'device' ]; then
    local team
    team="$(detect_team_id)"
    if [ -z "$team" ]; then
      err "Không đọc được Development Team — cài lên máy thật CẦN ký code."
      err "Mở Xcode → Signing & Capabilities → chọn Team,"
      err "hoặc đặt IOS_TEAM_ID=XXXXXXXXXX ./dev.sh"
      return 1
    fi
    # `-allowProvisioningUpdates`: cho phép xcodebuild tự tạo/cập nhật
    # profile, App ID, chứng chỉ với Apple (cần Apple ID đã đăng nhập trong
    # Xcode → Accounts). THIẾU cờ này thì build máy thật dừng ở
    # "No profiles for '...' were found ... Automatic signing is disabled and
    # unable to generate a profile. To enable automatic signing, pass
    # -allowProvisioningUpdates to xcodebuild."
    #
    # `-allowProvisioningDeviceRegistration`: tự đăng ký UDID máy thật với
    # team nếu chưa có (free provisioning giới hạn 3 máy — vẫn đủ dùng).
    signing=(DEVELOPMENT_TEAM="$team" CODE_SIGN_STYLE=Automatic
      -allowProvisioningUpdates -allowProvisioningDeviceRegistration)
  else
    signing=(CODE_SIGNING_ALLOWED=NO)
  fi

  # Destination máy thật PHẢI là `platform=iOS,id=<UDID>` — KHÔNG ghép
  # `generic/` với `id`: generic = "Any iOS Device", Xcode bỏ qua `id` và
  # log ra cảnh báo `Device <DVTiPhonePlaceholder ... Any iOS Device> is
  # missing operatingSystemVersion`. Hệ quả: máy không được đăng ký UDID
  # nên bước tạo provisioning profile không biết máy nào.
  log "xcodebuild destination: ${destination} (${kind})"

  # KHÔNG `-quiet`: cần log đầy đủ để đọc khi lỗi.
  xcodebuild \
    -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -configuration Release \
    -destination "$destination" \
    -derivedDataPath "$derived" \
    "${signing[@]}" \
    build >>"$BUILD_LOG" 2>&1 || exit_code=$?

  if [ "$exit_code" -ne 0 ]; then
    log "xcodebuild THẤT BẠI (exit=${exit_code})"
    return "$exit_code"
  fi

  log "xcodebuild THÀNH CÔNG"
  return 0
}

# Gợi ý cách sửa khi build máy thật lỗi ký code — đọc 2 lỗi thường gặp trong
# log, KHÔNG đoán: chỉ in khi chuỗi có thật trong log.
signing_hint() {
  [ -n "${BUILD_LOG:-}" ] && [ -f "$BUILD_LOG" ] || return 0

  if grep -q 'No Account for Team' "$BUILD_LOG" 2>/dev/null; then
    err "Xcode chưa có tài khoản Apple ID cho team này."
    err "Mở Xcode → Settings → Accounts → thêm Apple ID (bản miễn phí là đủ)."
    return 0
  fi

  if grep -q 'No profiles for' "$BUILD_LOG" 2>/dev/null; then
    err "Chưa có provisioning profile cho bundle id này."
    err "Kiểm tra: Apple ID đã thêm trong Xcode → Accounts; team đúng;"
    err "máy đã tin cậy Mac (Trust); hoặc đã đủ 3 máy theo giới hạn free."
    return 0
  fi
}

# Đường dẫn file .app sau khi build. $1 = `device` | `simulator`.
#
# PHẢI truyền kind: DerivedData giữ lại bản build CŨ của đích kia, nếu không
# phân biệt thì build giả lập xong lại lấy nhầm .app của máy thật (cũ).
built_app_path() {
  local kind="${1:-device}"
  local dir
  if [ "$kind" = 'simulator' ]; then
    dir="${PROJECT_DIR}/build/DerivedData/Build/Products/Release-iphonesimulator"
  else
    dir="${PROJECT_DIR}/build/DerivedData/Build/Products/Release-iphoneos"
  fi

  if [ -d "${dir}/${SCHEME}.app" ]; then
    printf '%s' "${dir}/${SCHEME}.app"
  fi
}

# ─── Hành động ───────────────────────────────────────────────────────────────

cmd_run() {
  require_macos
  require_xcode
  if ! ensure_project; then
    err "Không sinh được project → không build được."
    return 1
  fi
  start_log

  local bundle device simulator
  bundle="$(app_bundle_id)"

  device="$(detect_iphone_udid)"
  simulator="$(detect_simulator_udid)"

  if [ -z "$device" ] && has_paired_iphone; then
    warn "iPhone đã ghép nhưng chưa CẮM CÁP (không có transport wired) —"
    warn "cắm cáp để build lên máy thật; lần này chạy trên giả lập."
  fi

  local status=0
  if [ -n "$device" ]; then
    info "Thiết bị: iPhone thật (${device})"
    run_on_device "$device" "$bundle" || status=1
  elif [ -n "$simulator" ]; then
    info "Thiết bị: giả lập (${simulator})"
    run_on_simulator "$simulator" "$bundle" || status=1
  else
    err "Không có iPhone thật và không có giả lập nào."
    err "Bật Xcode → Settings → Components → tải iOS Simulator runtime."
    # Vẫn đẩy log: nguyên nhân nằm trong log build, và đây cũng là lúc cần đọc.
    push_logs
    # Không `exit`: watch phải sống tiếp (có thể Sếp vừa cắm máy / chưa tải
    # xong giả lập). `run` một lần vẫn nhận mã lỗi 1.
    return 1
  fi

  echo
  dim "Log build : ${BUILD_LOG}"
  [ -n "$RUNTIME_LOG" ] && dim "Log chạy  : ${RUNTIME_LOG}"
  dim "Xem log   : ./dev.sh logs"

  # Đẩy log NGAY CẢ KHI BUILD LỖI — lỗi mới là lúc cần đọc log nhất.
  push_logs

  return "$status"
}

run_on_device() {
  local device="$1" bundle="$2"

  # Máy khoá thì xcodebuild chờ 60s rồi chết (exit 70) — chờ Sếp mở khoá trước.
  # Trả 1 khi máy vẫn khoá sau timeout: không build tiếp, watch sẽ thử lại.
  if ! wait_device_unlocked "$device"; then
    err "Máy vẫn khoá — bỏ qua lần build này."
    return 1
  fi

  if ! build_app "platform=iOS,id=${device}" device; then
    err "Build THẤT BẠI."
    signing_hint
    err "Xem: tail -50 ${BUILD_LOG}"
    return 1
  fi
  ok "Build xong."

  # Cài + chạy bằng devicectl (không cần Xcode GUI).
  local app_path
  app_path="$(built_app_path device)"
  if [ -z "$app_path" ]; then
    err "Không tìm thấy ${SCHEME}.app sau khi build."
    return 1
  fi

  if ! xcrun devicectl device install app --device "$device" "$app_path" \
      >>"$BUILD_LOG" 2>&1; then
    err "Cài app lên iPhone THẤT BẠI — xem log."
    return 1
  fi
  ok "Đã cài app."

  if launch_app_on_device "$device" "$bundle"; then
    ok "Đã mở app."
    return 0
  fi

  # Máy khoá / chưa tin cậy developer → chờ Sếp mở khoá rồi thử lại.
  # Chờ hết giờ KHÔNG phải lỗi build: app đã cài xong. Vẫn trả 0 để watch
  # không báo nhầm "Build THẤT BẠI".
  if ! wait_unlock_and_launch "$device" "$bundle"; then
    warn "App đã cài nhưng chưa mở được — Sếp mở tay trên máy."
  fi
  return 0
}

run_on_simulator() {
  local simulator="$1" bundle="$2"

  if ! build_app "platform=iOS Simulator,id=${simulator}" simulator; then
    err "Build THẤT BẠI."
    err "Xem: tail -50 ${BUILD_LOG}"
    return 1
  fi
  ok "Build xong."

  xcrun simctl boot "$simulator" >/dev/null 2>&1 || true
  xcrun simctl bootstatus "$simulator" -b >/dev/null 2>&1 || true
  open -a Simulator >/dev/null 2>&1 || true

  local app_path
  app_path="$(built_app_path simulator)"
  if [ -z "$app_path" ]; then
    err "Không tìm thấy ${SCHEME}.app sau khi build."
    return 1
  fi

  xcrun simctl install "$simulator" "$app_path" >>"$BUILD_LOG" 2>&1 || {
    err "Cài app lên giả lập THẤT BẠI — xem log."
    return 1
  }
  ok "Đã cài app."

  RUNTIME_LOG="${LOG_DIR}/runtime-${STAMP}.log"
  # Bắt log của app khi nó chạy — nếu app tắt ngay khi mở, log ở đây.
  xcrun simctl spawn "$simulator" log stream \
    --predicate "process == \"${SCHEME}\"" \
    --style compact >"$RUNTIME_LOG" 2>&1 &
  local stream_pid=$!

  if xcrun simctl launch "$simulator" "$bundle" >/dev/null 2>&1; then
    ok "Đã mở app."
  else
    warn "Không mở được app trên giả lập."
  fi

  # Để log stream chạy 20 giây rồi dừng (đủ bắt lỗi khởi động).
  sleep 20
  kill "$stream_pid" 2>/dev/null || true
}

cmd_build() {
  require_macos
  require_xcode
  if ! ensure_project; then
    err "Không sinh được project → không build được."
    exit 1
  fi
  start_log

  local device simulator
  device="$(detect_iphone_udid)"
  simulator="$(detect_simulator_udid)"

  if [ -n "$device" ]; then
    if ! wait_device_unlocked "$device"; then
      err "Máy vẫn khoá — không build lần này."
      err "Xem: tail -50 ${BUILD_LOG}"; exit 1
    fi
    build_app "platform=iOS,id=${device}" device || {
      err "Build THẤT BẠI."; signing_hint; err "Xem: tail -50 ${BUILD_LOG}"; exit 1
    }
  elif [ -n "$simulator" ]; then
    build_app "platform=iOS Simulator,id=${simulator}" simulator || {
      err "Build THẤT BẠI."; err "Xem: tail -50 ${BUILD_LOG}"; exit 1
    }
  else
    build_app "generic/platform=iOS" device || {
      err "Build THẤT BẠI."; signing_hint; err "Xem: tail -50 ${BUILD_LOG}"; exit 1
    }
  fi

  ok "Build THÀNH CÔNG — log: ${BUILD_LOG}"
  dim "Xem lỗi: grep -n error: ${BUILD_LOG}"
}

cmd_generate() {
  require_macos

  if ! command -v xcodegen >/dev/null 2>&1; then
    err "Cần XcodeGen: brew install xcodegen"
    exit 1
  fi

  xcodegen generate
  ok "Đã sinh portalapp.xcodeproj"
}

cmd_status() {
  require_macos

  info "Thư mục project: ${PROJECT_DIR}"
  echo

  local device simulator
  device="$(detect_iphone_udid)"
  simulator="$(detect_simulator_udid)"

  if [ -n "$device" ]; then
    ok "iPhone thật: ${device}"
  else
    dim "iPhone thật: không có"
  fi

  if [ -n "$simulator" ]; then
    ok "Giả lập    : ${simulator}"
  else
    dim "Giả lập    : không có"
  fi

  echo
  if [ -f "${LOG_DIR}/latest.log" ]; then
    info "Log gần nhất: ${LOG_DIR}/$(readlink "${LOG_DIR}/latest.log" 2>/dev/null || echo latest.log)"
  else
    dim "Chưa có log nào."
  fi
  dim "Build lại: ./dev.sh run"
}

cmd_logs() {
  if [ ! -f "${LOG_DIR}/latest.log" ]; then
    err "Chưa có log tại ${LOG_DIR}/latest.log"
    err "Chạy: ./dev.sh run"
    exit 1
  fi

  tail -f "${LOG_DIR}/latest.log"
}

# ─── Watch GitHub ────────────────────────────────────────────────────────────

# Mất mạng → `git ls-remote` fail. Phải `|| true`: nếu không, `set -e` +
# `pipefail` sẽ GIẾT vòng watch chỉ vì rớt mạng tạm thời. Rỗng = chưa đọc được.
remote_head() {
  git ls-remote origin "refs/heads/${WATCH_BRANCH}" 2>/dev/null | cut -f1 || true
}

# Dấu vân tay nội dung dev.sh — để biết `git pull` có cập nhật chính script.
script_hash() {
  cksum "$SCRIPT_PATH" 2>/dev/null | awk '{print $1}' || true
}

# Chạy lại CHÍNH script này với lời gọi gốc + môi trường hiện tại.
#
# - `exec`: thay thế tiến trình, không để lại tiến trình cũ mồ côi (watch cũ
#   và watch mới cùng build sẽ đánh nhau).
# - export các biến cấu hình trước khi exec: người dùng có thể đặt dạng biến
#   shell chưa export (`WATCH_BRANCH=dev ./dev.sh`) — exec chỉ truyền môi
#   trường, nên phải export để không mất cấu hình.
# - `ORIGINAL_ARGS` rỗng (gọi `./dev.sh` không tham số) thì exec không tham số
#   → default watch. Phải tách nhánh: bash 3.2 (macOS) + `set -u` sẽ báo lỗi
#   khi mở rộng mảng rỗng.
reexec_self() {
  export LOG_PUSH_HOST IOS_DEVICE IOS_SIMULATOR WATCH_BRANCH WATCH_INTERVAL IOS_TEAM_ID

  # Ghi lại lần tự chạy lại để Bột đọc được qua logs/.
  #
  # KHÔNG dùng "${ORIGINAL_ARGS[*]:-}": bash 3.2 của macOS + `set -u` báo
  # "unbound variable" khi mảng RỖNG — sẽ làm hỏng đúng lúc cần chạy lại.
  local args_text=""
  if [ "${#ORIGINAL_ARGS[@]}" -gt 0 ]; then
    args_text="${ORIGINAL_ARGS[*]}"
  fi

  mkdir -p "$LOG_DIR" 2>/dev/null || true
  {
    printf '[%s] re-exec dev.sh (hash=%s) args=[%s] branch=%s interval=%s push=%s\n' \
      "$(date '+%Y-%m-%d %H:%M:%S')" "$(script_hash)" \
      "$args_text" "$WATCH_BRANCH" "$WATCH_INTERVAL" "${LOG_PUSH_HOST:-}"
  } >>"${LOG_DIR}/restarts.log" 2>/dev/null || true

  if [ "${#ORIGINAL_ARGS[@]}" -gt 0 ]; then
    exec "$SCRIPT_PATH" "${ORIGINAL_ARGS[@]}"
  fi
  exec "$SCRIPT_PATH"
}

cmd_watch() {
  require_macos
  require_xcode

  if ! command -v git >/dev/null 2>&1; then
    err "Cần git để theo dõi GitHub."
    exit 1
  fi

  local last_remote current_remote
  last_remote="$(remote_head)"

  if [ -z "$last_remote" ]; then
    # Mất mạng / chưa fetch được lúc mới chạy: KHÔNG thoát — vẫn vào vòng
    # lặp, có mạng lại thì tự bắt nhịp.
    warn "Chưa đọc được commit trên GitHub (origin/${WATCH_BRANCH}) — sẽ thử lại."
  fi

  info "Theo dõi GitHub: origin/${WATCH_BRANCH} (mỗi ${WATCH_INTERVAL}s)"
  info "Log: ${LOG_DIR}/"
  echo

  # Local có thể đang LÙI sau remote (pull lần trước thất bại, hoặc mới
  # checkout commit cũ). Lúc đó `last_remote` = head remote, nên vòng lặp
  # thấy "không có commit mới" mãi và build bản cũ.
  # → pull một lần ngay khi khởi động nếu head local khác head remote.
  local local_head hash_before_start hash_after_start
  local_head="$(git rev-parse HEAD 2>/dev/null || true)"
  if [ -n "$last_remote" ] && [ "$local_head" != "$last_remote" ]; then
    info "Local đang khác origin/${WATCH_BRANCH} — pull trước khi build..."
    hash_before_start="$(script_hash)"
    if git pull --ff-only origin "$WATCH_BRANCH" >/dev/null 2>&1; then
      ok "Đã cập nhật local lên ${last_remote:0:8}."

      # Pull này có thể đã sửa CHÍNH dev.sh → phải chạy lại bằng code mới,
      # nếu không thì cả phiên watch dùng script cũ đến hết.
      hash_after_start="$(script_hash)"
      if [ "$hash_after_start" != "$hash_before_start" ]; then
        echo
        ok "dev.sh vừa được cập nhật — tự chạy lại với cấu hình hiện tại..."
        echo
        reexec_self
      fi
    else
      warn "Không pull được lúc khởi động (local có thay đổi chưa commit?)."
    fi
  fi

  # Build lần đầu TRƯỚC khi vào watch (để chắc chắn app đã cài).
  # Lỗi KHÔNG làm chết watch — chỉ báo rồi chờ commit tiếp.
  if ! cmd_run; then
    warn "Lần chạy đầu THẤT BẠI — vẫn tiếp tục watch. Xem log: ${BUILD_LOG}"
  fi

  echo
  info "Đang chờ commit mới trên GitHub (Ctrl-C để dừng)..."
  trap 'echo; info "Đã dừng watch."; exit 0' INT TERM

  while true; do
    sleep "$WATCH_INTERVAL"

    current_remote="$(remote_head)"
    if [ -z "$current_remote" ] || [ "$current_remote" = "$last_remote" ]; then
      continue
    fi

    echo
    ok "GitHub có commit mới: ${current_remote:0:8} — $(date '+%H:%M:%S')"

    # Ghi dấu vân tay dev.sh TRƯỚC khi pull để biết pull có sửa chính script.
    local hash_before hash_after
    hash_before="$(script_hash)"

    # Pull lỗi (file local sửa tay, đang ở branch khác...) → DỪNG lần này,
    # KHÔNG build code cũ rồi báo như vừa cập nhật.
    if ! git pull --ff-only origin "$WATCH_BRANCH" >/dev/null 2>&1; then
      err "git pull origin/${WATCH_BRANCH} THẤT BẠI — không cập nhật được."
      err "Có thay đổi local chưa commit? Xem: git status"
      err "Bỏ qua commit này, sẽ thử lại ở vòng sau."
      continue
    fi

    # CHỈ cập nhật sau khi pull THÀNH CÔNG: pull lỗi thì vòng sau còn thấy
    # commit này và thử lại (sửa file local xong là tự pull bù). Gán trước
    # pull thì commit đó bị bỏ vĩnh viễn tới khi có commit mới.
    last_remote="$current_remote"

    # dev.sh VỪA ĐỔI → chạy lại CHÍNH script này với cấu hình + lời gọi gốc.
    # Tiến trình đang chạy vẫn là code cũ trong bộ nhớ của bash.
    hash_after="$(script_hash)"
    if [ "$hash_after" != "$hash_before" ]; then
      echo
      ok "dev.sh vừa được cập nhật — tự chạy lại với cấu hình hiện tại..."
      echo
      reexec_self
    fi

    STAMP="$(date '+%Y%m%d-%H%M%S')"
    RUNTIME_LOG=""
    if ! cmd_run; then
      warn "Lần chạy THẤT BẠI — vẫn tiếp tục watch commit kế tiếp."
      warn "Log: ${BUILD_LOG}"
    fi
  done
}

# ─── Điều hướng ──────────────────────────────────────────────────────────────

# KHÔNG tham số → watch (Sếp chỉ cần chạy `./dev.sh`).
DEFAULT_CMD="watch"
if [ $# -eq 0 ]; then
  set -- "$DEFAULT_CMD"
fi

case "${1:-}" in
  start)    shift; cmd_watch "$@" ;;
  watch)    shift; cmd_watch "$@" ;;
  run)      shift; cmd_run "$@" ;;
  build)    shift; cmd_build "$@" ;;
  status)   cmd_status ;;
  logs)     cmd_logs ;;
  generate) cmd_generate ;;
  *)
    cat <<EOF
dev.sh — build + chạy app iOS (SwiftUI)

  ./dev.sh            watch (MẶC ĐỊNH): tự pull → build → cài → chạy, lặp lại
  ./dev.sh run        build + cài + chạy MỘT lần
  ./dev.sh build      chỉ build, không cài
  ./dev.sh start      giống watch
  ./dev.sh status     xem máy/giả lập đang có
  ./dev.sh logs       theo dõi log lần chạy gần nhất
  ./dev.sh generate   sinh portalapp.xcodeproj từ project.yml

Biến môi trường:
  IOS_DEVICE       UDID/tên iPhone thật (trống = tự phát hiện; CHỈ lấy máy
                   đang CẮM CÁP USB, máy đã ghép nhưng không cắm bị bỏ qua)
  IOS_SIMULATOR    UDID giả lập (trống = tự chọn)
  IOS_TEAM_ID      Development Team để ký (trống = đọc pbxproj / chứng chỉ)
  WATCH_INTERVAL   chu kỳ kiểm GitHub, giây (mặc định 60)
  WATCH_BRANCH     nhánh theo dõi (mặc định main)
  LOG_PUSH_HOST    vd root@10.0.0.122 — đẩy log sang máy khác (tuỳ chọn)

Log: ${LOG_DIR}/
  build-<thời-gian>.log    output xcodebuild + ghi chú của script
  runtime-<thời-gian>.log  log app khi chạy trên giả lập
  restarts.log             các lần dev.sh tự chạy lại (khi script được cập nhật)
  latest.log               bản build mới nhất
EOF
    exit 1
    ;;
esac
