#!/usr/bin/env node
/**
 * Chặn lỗi "app tắt ngay khi mở trên iOS 26".
 *
 * VÌ SAO CẦN
 * ----------
 * Ngày 2026-12-13, iPhone Sếp (iOS 26) mở app là tắt, không log JS. Gốc:
 *
 * 1. `Stack` mặc định của `expo-router` dùng `@react-navigation/native-stack`
 * 2. Native-stack render `ScreenStackItem` của `react-native-screens`
 * 3. `ScreenStackItem.tsx:157`:
 *      const shouldUseSafeAreaView = isIOS26OrHigher;
 *    `PlatformUtils.ts:3`:
 *      parseInt(Platform.Version, 10) >= 26
 * 4. Nên iOS 26+ bọc MỌI screen trong <RNSSafeAreaView>
 * 5. `RNSSafeAreaViewShadowNode.cpp:39-42`:
 *      auto state = std::static_pointer_cast<...>(getState());
 *      auto stateData = state->getData();    // KHÔNG kiểm null
 * 6. `state` null → SIGSEGV → app tắt, trước khi React render
 *
 * Bug CHƯA vá ở bất kỳ bản nào: đã đọc source 4.30.1, 4.31.0,
 * 4.32.0-nightly — cả ba cùng dòng `state->getData()`.
 *
 * LUẬT
 * ----
 * Mọi `_layout` dùng Stack PHẢI import từ `expo-router/js-stack`
 * (JS thuần, render `Screens.Screen`), KHÔNG từ `expo-router`
 * (native stack, render `ScreenStackItem` → RNSSafeAreaView).
 *
 * Chạy: `npm run check`
 * Chi tiết: docs/TESTING.md §2b
 */

const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');
const APP = path.join(ROOT, 'src', 'app');

function walk(dir) {
  const out = [];

  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);

    if (entry.isDirectory()) {
      out.push(...walk(full));
    } else if (/\.(ts|tsx)$/.test(entry.name)) {
      out.push(full);
    }
  }

  return out;
}

function main() {
  if (!fs.existsSync(APP)) {
    console.error(`Không thấy ${APP}`);
    process.exit(2);
  }

  const problems = [];

  for (const file of walk(APP)) {
    const source = fs.readFileSync(file, 'utf8');
    const lines = source.split('\n');

    for (let i = 0; i < lines.length; i += 1) {
      const line = lines[i];

      /*
       * Bắt:  import { Stack } from 'expo-router';
       *       import { Stack, ... } from "expo-router";
       *
       * Bỏ qua:
       *       import { Stack } from 'expo-router/js-stack';   (đúng)
       *       import { Drawer } from 'expo-router/drawer';    (không phải Stack)
       *       import { router } from 'expo-router';           (không phải Stack)
       */
      if (/from\s+['"]expo-router['"]/.test(line) && /\bStack\b/.test(line)) {
        problems.push({
          file: path.relative(ROOT, file),
          line: i + 1,
          text: line.trim(),
        });
      }
    }
  }

  if (problems.length === 0) {
    console.log('Sạch — Stack đều import từ expo-router/js-stack (an toàn iOS 26).');
    process.exit(0);
  }

  console.error('PHÁT HIỆN Stack import từ "expo-router" — sẽ crash trên iOS 26.\n');

  for (const p of problems) {
    console.error(`  ${p.file}:${p.line}`);
    console.error(`    ${p.text}`);
    console.error('    Import native stack -> ScreenStackItem -> RNSSafeAreaView');
    console.error('    -> adjustLayoutWithState() deref state null -> SIGSEGV.');
    console.error("    Sửa: import { Stack } from 'expo-router/js-stack';\n");
  }

  console.error(`Tổng: ${problems.length} vi phạm.`);
  console.error('Chi tiết: docs/TESTING.md §2b');
  process.exit(1);
}

main();
