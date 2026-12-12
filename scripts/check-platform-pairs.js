#!/usr/bin/env node
/**
 * Kiểm tra mọi module storage có CẶP `.ts` + `.web.ts`.
 *
 * VÌ SAO CẦN
 * ----------
 * Ngày 2026-12-12 em tạo `storage/vatTuRepo.ts` mà QUÊN `vatTuRepo.web.ts`.
 * Kết quả trên web: "0 vật tư đang dùng", spinner quay mãi — vì `openDatabase`
 * ở web ném lỗi và không có fallback.
 *
 * Cùng ngày, `expo-sqlite` gây app tắt ngay khi mở vì bundle mobile nạp phải
 * module native lúc import. Cả hai đều là lỗi "chỉ test một nền tảng".
 *
 * LUẬT
 * ----
 * File trong `src/storage/` chạm SQLite phải có bản `.web.ts` không chạm
 * SQLite, để Metro chọn theo nền tảng. Thiếu một nửa = nền tảng kia hỏng.
 *
 * Chạy: `npm run check`
 */

const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');
const STORAGE = path.join(ROOT, 'src', 'storage');

/**
 * File BẮT BUỘC có cặp `.ts` + `.web.ts`.
 *
 * Suy ra từ thực tế: module nào import `expo-sqlite` hoặc bọc localStorage đều
 * phải tách đôi. `db`, `menuRepo`, `dictRepo` đã có; thêm module mới thì thêm
 * vào đây.
 */
const REQUIRED_PAIRS = ['db', 'menuRepo', 'dictRepo'];

function main() {
  if (!fs.existsSync(STORAGE)) {
    console.error(`Không thấy thư mục ${STORAGE}`);
    process.exit(2);
  }

  const problems = [];

  for (const base of REQUIRED_PAIRS) {
    const native = path.join(STORAGE, `${base}.ts`);
    const web = path.join(STORAGE, `${base}.web.ts`);

    if (!fs.existsSync(native)) {
      problems.push(`Thiếu ${path.relative(ROOT, native)}`);
    }

    if (!fs.existsSync(web)) {
      problems.push(
        `Thiếu ${path.relative(ROOT, web)} — nền tảng web sẽ hỏng im lặng.`,
      );
    }
  }

  /*
   * Kiểm tra ngược: file `.web.ts` KHÔNG được import `expo-sqlite` tĩnh.
   * Nếu có, bundle web sẽ kéo wasm và vỡ (Metro SDK 58 không resolve wasm).
   */
  for (const entry of fs.readdirSync(STORAGE)) {
    if (!entry.endsWith('.web.ts')) {
      continue;
    }

    const source = fs.readFileSync(path.join(STORAGE, entry), 'utf8');

    if (/^\s*import\s+(?!type\s)[^;]*from\s+['"]expo-sqlite['"]/m.test(source)) {
      problems.push(
        `${path.relative(ROOT, path.join(STORAGE, entry))} import tĩnh expo-sqlite — bundle web sẽ vỡ.`,
      );
    }
  }

  if (problems.length === 0) {
    console.log(`Sạch — ${REQUIRED_PAIRS.length} module storage đều có cặp .ts + .web.ts.`);
    process.exit(0);
  }

  console.error('PHÁT HIỆN thiếu bản nền tảng:\n');

  for (const p of problems) {
    console.error(`  ${p}`);
  }

  console.error('\nChi tiết: docs/TESTING.md §3');
  process.exit(1);
}

main();
