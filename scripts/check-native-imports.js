#!/usr/bin/env node
/**
 * Chặn lỗi "app tắt ngay khi mở" do import TĨNH thư viện native.
 *
 * VÌ SAO CẦN SCRIPT NÀY
 * ---------------------
 * Ngày 2026-12-12 app tắt ngay khi mở (Sếp báo). Gốc:
 *
 *   node_modules/expo-sqlite/build/ExpoSQLite.js
 *   import { requireNativeModule } from 'expo';
 *   export default requireNativeModule('ExpoSQLite');     // throw nếu thiếu
 *
 * `expo-sqlite` ném lỗi NGAY KHI NẠP MODULE, chưa cần gọi hàm. Em lại
 * `import * as SQLite from 'expo-sqlite'` trong `storage/db.ts`, và
 * `db.ts` nằm trong chuỗi nạp lúc khởi động:
 *
 *   app/(drawer)/_layout.tsx -> MenuTree -> menuSync -> menuStore -> db.ts
 *
 * Kết quả: throw trước khi React render -> app TẮT NGAY, không log JS.
 *
 * Web không lộ vì Metro tự chọn `db.web.ts`. **Chỉ test web là bỏ sót.**
 *
 * LUẬT
 * ----
 * Thư viện native KHÔNG được `import` tĩnh trong bất kỳ file nào thuộc
 * `src/`. Phải:
 *
 *   import type { Foo } from 'expo-sqlite';          // OK — bị xoá khi build
 *   const mod = await import('expo-sqlite');          // OK — trong hàm
 *
 * Cấm:
 *
 *   import * as SQLite from 'expo-sqlite';            // SAI
 *   import { openDatabaseAsync } from 'expo-sqlite';  // SAI
 *
 * Chạy: `npm run check`
 * Thoát code 1 nếu vi phạm — dùng được trong CI.
 */

const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');
const SRC = path.join(ROOT, 'src');

/**
 * Thư viện native có thể ném lỗi ở module scope.
 *
 * Danh sách này KHÔNG chép tay từ trí nhớ — sinh từ expo-module.config.json
 * của từng package trong node_modules (khai báo `apple`/`android`) và bổ sung
 * các thư viện React Native thuần cũng có hành vi tương tự.
 */
const NATIVE_MODULES = [
  // Sinh từ expo-module.config.json có apple/android
  'expo-asset',
  'expo-constants',
  'expo-device',
  'expo-file-system',
  'expo-font',
  'expo-glass-effect',
  'expo-image',
  'expo-keep-awake',
  'expo-linking',
  'expo-modules-core',
  'expo-modules-jsi',
  'expo-router',
  'expo-secure-store',
  'expo-splash-screen',
  'expo-sqlite',
  'expo-status-bar',
  'expo-symbols',
  'expo-system-ui',
  'expo-web-browser',
  // Thư viện native khác — cùng rủi ro
  'react-native-gesture-handler',
  'react-native-reanimated',
  'react-native-screens',
  'react-native-safe-area-context',
];

/**
 * Module AN TOÀN khi import tĩnh — ĐÃ ĐỌC SOURCE xác nhận, không đoán.
 *
 * Hai nhóm:
 *
 * 1. `requireOptionalNativeModule` — trả null thay vì throw khi thiếu native
 *    code. Đọc `node_modules/<pkg>/build/Expo*.js` để xác nhận.
 * 2. Không phải native module — chỉ là component/hạ tầng JS.
 *
 * KHÔNG thêm vào đây để "cho qua". Thêm thì ghi rõ lý do.
 */
const ALLOWED_STATIC = new Set([
  // requireOptionalNativeModule — an toàn theo source
  'expo-status-bar',
  'expo-constants',
  'expo-font',
  // Hạ tầng routing/UI — app không chạy được nếu không import
  'expo-router',
  'react-native-safe-area-context',
  'react-native-screens',
  'react-native-gesture-handler',
]);

/** Duyệt file .ts/.tsx trong src/. */
function walk(dir) {
  const out = [];

  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);

    if (entry.isDirectory()) {
      out.push(...walk(full));
    } else if (/\.(ts|tsx)$/.test(entry.name) && !entry.name.endsWith('.d.ts')) {
      out.push(full);
    }
  }

  return out;
}

/**
 * Tìm import TĨNH một thư viện native trong nội dung file.
 *
 * Bắt:
 *   import ... from 'pkg'
 *   import 'pkg'
 *   export ... from 'pkg'
 * Bỏ qua:
 *   import type ... from 'pkg'      (bị xoá khi biên dịch)
 *   import('pkg')                   (nạp động — OK)
 */
function findStaticImports(source, pkg) {
  const hits = [];
  const lines = source.split('\n');
  const escaped = pkg.replace(/[/\\^$*+?.()|[\]{}]/g, '\\$&');

  // `import type` bị TypeScript xoá hoàn toàn -> an toàn.
  const staticRe = new RegExp(
    `^\\s*(?:import|export)\\s+(?!type\\s)(?:[^'"]*?from\\s+)?['"]${escaped}['"]`,
  );

  for (let i = 0; i < lines.length; i += 1) {
    const line = lines[i];

    if (!line.includes(pkg)) {
      continue;
    }

    if (staticRe.test(line)) {
      hits.push({ line: i + 1, text: line.trim() });
    }
  }

  return hits;
}

function main() {
  if (!fs.existsSync(SRC)) {
    console.error(`Không thấy thư mục ${SRC}`);
    process.exit(2);
  }

  const files = walk(SRC);
  const problems = [];

  for (const file of files) {
    const source = fs.readFileSync(file, 'utf8');

    for (const pkg of NATIVE_MODULES) {
      if (ALLOWED_STATIC.has(pkg)) {
        continue;
      }

      for (const hit of findStaticImports(source, pkg)) {
        problems.push({
          file: path.relative(ROOT, file),
          line: hit.line,
          pkg,
          text: hit.text,
        });
      }
    }
  }

  if (problems.length === 0) {
    console.log(`Sạch — ${files.length} file trong src/, không import tĩnh thư viện native.`);
    process.exit(0);
  }

  console.error('PHÁT HIỆN import TĨNH thư viện native — app có thể tắt ngay khi mở.\n');

  for (const p of problems) {
    console.error(`  ${p.file}:${p.line}`);
    console.error(`    ${p.text}`);
    console.error(`    "${p.pkg}" ném lỗi ngay khi nạp module nếu bản build thiếu native code.`);
    console.error('    Sửa: import type ... from (nếu chỉ cần kiểu)');
    console.error('         hoặc await import(...) bên trong hàm, có try/catch.\n');
  }

  console.error(`Tổng: ${problems.length} vi phạm.`);
  console.error('Chi tiết: docs/TESTING.md §2');
  process.exit(1);
}

main();
