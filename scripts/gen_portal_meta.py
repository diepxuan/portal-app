#!/usr/bin/env python3
"""
Sinh metadata màn hình native từ mã nguồn Portal (repo ../portal).

Đọc (KHÔNG sửa) Portal:
  - diepxuan/laravel-catalog/src/Http/Api/V1/**/*Controller.php
  - diepxuan/laravel-catalog/src/Http/Resources/V1/**
  - diepxuan/laravel-catalog/src/Queries/**
  - diepxuan/laravel-catalog/resources/views/** (nhãn tiếng Việt)
  - diepxuan/laravel-catalog/src/Http/Livewire/**

Xuất ra: PortalApp/Core/PortalScreens.generated.swift

Chạy: python3 scripts/gen_portal_meta.py [đường-dẫn-portal]
"""
import glob, html, json, os, re, sys, collections

HERE = os.path.dirname(os.path.abspath(__file__))
APP_ROOT = os.path.dirname(HERE)
PORTAL = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(APP_ROOT, '..', 'portal'))
CAT = os.path.join(PORTAL, 'diepxuan', 'laravel-catalog')
SRC = os.path.join(CAT, 'src')

# ---------------------------------------------------------------- class map
FQ_TO_FILE = {}
for base_dir, ns in [
    (os.path.join(SRC, 'Http/Api/V1'), 'Diepxuan\\Catalog\\Http\\Api\\V1'),
    (os.path.join(SRC, 'Http/Resources/V1'), 'Diepxuan\\Catalog\\Http\\Resources\\V1'),
    (os.path.join(SRC, 'Queries'), 'Diepxuan\\Catalog\\Queries'),
]:
    for f in sorted(glob.glob(base_dir + '/**/*.php', recursive=True)):
        rel = os.path.relpath(f, base_dir)[:-4].replace(os.sep, '\\')
        FQ_TO_FILE[ns + '\\' + rel] = f


def parse_namespace(src):
    m = re.search(r'^namespace\s+([^;]+);', src, re.M)
    return m.group(1).strip() if m else ''


def parse_imports(src):
    out = {}
    for m in re.finditer(r'^use\s+([^;]+?)(?:\s+as\s+(\w+))?;', src, re.M):
        fq = m.group(1).strip()
        alias = m.group(2) or fq.split('\\')[-1]
        out[alias] = fq
    return out


def parent_file(f):
    cache = {}
    def go(path):
        if path in cache:
            return cache[path]
        if not path or not os.path.exists(path):
            return None
        src = open(path, encoding='utf-8', errors='ignore').read()
        m = re.search(r'class\s+\w+\s+extends\s+([A-Za-z_\\][\w\\]*)', src)
        if not m:
            return None
        raw = m.group(1)
        imp = parse_imports(src)
        ns = parse_namespace(src)
        if raw.split('\\')[0] in imp and '\\' not in raw:
            fq = imp[raw.split('\\')[0]] + ('\\' + '\\'.join(raw.split('\\')[1:]) if '\\' in raw else '')
        elif raw.startswith('\\'):
            fq = raw[1:]
        else:
            cand = ns + '\\' + raw
            fq = cand if cand in FQ_TO_FILE else raw
        return FQ_TO_FILE.get(fq)
    out = []
    cur = f
    seen = set()
    while cur and cur not in seen and os.path.exists(cur):
        seen.add(cur)
        src = open(cur, encoding='utf-8', errors='ignore').read()
        out.append((cur, src))
        cur = go(cur)
    return out


def import_fq(src, suffix, imp=None):
    imp = imp or parse_imports(src)
    for fq in imp.values():
        if fq.endswith(suffix):
            return fq
    return None


def snake(name):
    s = re.sub(r'(?<!^)(?=[A-Z])', '_', name).lower()
    return s


# ---------------------------------------------------------------- labels
VI_RE = re.compile(r'[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ]', re.I)


def clean_text(t):
    t = re.sub(r'<[^>]+>', ' ', t)
    t = html.unescape(t)
    t = re.sub(r'\{\{.*?\}\}', ' ', t)
    t = re.sub(r'@\w+(\([^)]*\))?', ' ', t)
    return ' '.join(t.split())


def norm_filter_key(prop):
    prop = prop.strip()
    if len(prop) > 1 and prop[0] == 'p' and prop[1].isupper():
        prop = prop[1:]
    return prop.lower()


# nhãn theo module và toàn cục
filter_labels_mod = collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
filter_labels_global = collections.defaultdict(collections.Counter)
field_labels_mod = collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
field_labels_global = collections.defaultdict(collections.Counter)
options_mod = collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
options_global = collections.defaultdict(collections.Counter)

PROP_RE = re.compile(r'wire:model(?:\.[a-z0-9.]+)*="([A-Za-z0-9_]+)"')


def accept_label(key, label, prop=None):
    if not label or len(label) > 60:
        return False
    if label == prop or re.fullmatch(r'p?[A-Za-z0-9_]+', label) and not VI_RE.search(label):
        # nhãn thô dạng mã khoá (pNgay1, ma_kho) — bỏ, không phải tiếng Việt
        if label.lower() == key.lower() or (prop and label == prop):
            return False
    if '{{' in label or '@' in label:
        return False
    return True


def add_field_label(module, key, label):
    key = key.strip().lower()
    if not key or not accept_label(key, label):
        return
    field_labels_mod[module][key][label] += 1
    field_labels_global[key][label] += 1


def add_filter_label(module, key, label, prop):
    if not accept_label(key, label, prop):
        return
    filter_labels_mod[module][key][label] += 1
    filter_labels_global[key][label] += 1


blade_files = sorted(glob.glob(os.path.join(CAT, 'resources/views/**/*.blade.php'), recursive=True))
for f in blade_files:
    s = open(f, encoding='utf-8', errors='ignore').read()
    rel = os.path.relpath(f, os.path.join(CAT, 'resources/views'))
    module = rel.split(os.sep)[0]

    # 1. Nhãn field từ map tường minh: 'ma_kho' => 'Mã kho'
    for k, v in re.findall(r"['\"]([a-z][a-z0-9_]{1,30})['\"]\s*=>\s*['\"]([^'\"]{2,60})['\"]", s):
        if VI_RE.search(v):
            add_field_label(module, k, v.strip())

    # 2. Nhãn từ bảng <thead><th> ... <tbody> $item->field
    for table in re.findall(r'<table[^>]*>(.*?)</table>', s, re.S):
        mt = re.search(r'<thead[^>]*>(.*?)</thead>', table, re.S)
        mb = re.search(r'<tbody[^>]*>(.*?)</tbody>', table, re.S)
        if not mt or not mb:
            continue
        ths = [clean_text(t) for t in re.findall(r'<th[^>]*>(.*?)</th>', mt.group(1), re.S)]
        refs = []
        for var, key in re.findall(r'\$(\w+)\s*(?:->|\[\s*[\'"])([a-zA-Z_][a-zA-Z0-9_]*)', mb.group(1)):
            if var == 'loop' or key in refs:
                continue
            refs.append(key)
        pairs = []
        if len(refs) == len(ths):
            pairs = list(zip(ths, refs))
        elif len(refs) == len(ths) - 1 and ths and ths[0] in ('#', '', 'STT'):
            pairs = list(zip(ths[1:], refs))
        for lab, key in pairs:
            if lab and lab not in ('#', 'STT') and len(lab) < 50:
                add_field_label(module, key, lab)

    # 3. Nhãn filter: <label>...</label> ... wire:model="pXxx"
    for m in re.finditer(r'<label[^>]*>(.*?)</label>.{0,600}?wire:model(?:\.[a-z0-9.]+)*="([A-Za-z0-9_]+)"', s, re.S):
        lab = clean_text(m.group(1))
        prop = m.group(2)
        add_filter_label(module, norm_filter_key(prop), lab, prop)

    # 4. Option của <select>
    for m in re.finditer(r'wire:model(?:\.[a-z0-9.]+)*="([A-Za-z0-9_]+)"[^>]*>(.*?)</select>', s, re.S):
        prop = m.group(1)
        key = norm_filter_key(prop)
        for val, lab in re.findall(r'<option[^>]*value="([^"]*)"[^>]*>(.*?)</option>', m.group(2), re.S):
            lab = clean_text(lab)
            if not lab or '{{' in lab or '{{' in val:
                continue
            options_mod[module][key][(val, lab)] += 1
            options_global[key][(val, lab)] += 1

# Livewire PHP: map field => 'nhãn' (reportColumnLabels...)
for f in sorted(glob.glob(os.path.join(SRC, 'Http/Livewire/**/*.php'), recursive=True)):
    s = open(f, encoding='utf-8', errors='ignore').read()
    # chỉ lấy các cặp có giá trị tiếng Việt
    for k, v in re.findall(r"['\"]([a-z][a-z0-9_]{1,30})['\"]\s*=>\s*['\"]([^'\"]{2,60})['\"]", s):
        if VI_RE.search(v):
            # module suy từ đường dẫn Livewire/<Module>/...
            rel = os.path.relpath(f, os.path.join(SRC, 'Http/Livewire'))
            mod = rel.split(os.sep)[0].lower()
            add_field_label(mod, k, v.strip())


def best(counter):
    if not counter:
        return None
    # Ưu tiên nhãn có dấu tiếng Việt, rồi số lần xuất hiện. Hoà nhau thì xếp
    # theo chữ cái — nếu không, thứ tự tuỳ vào thứ tự quét file (glob) nên mỗi
    # máy sinh ra nhãn khác nhau, khó soát diff.
    return sorted(
        counter.items(),
        key=lambda kv: (VI_RE.search(kv[0]) is not None, kv[1], kv[0]),
        reverse=True,
    )[0][0]


# ---------------------------------------------------------------- screens
screens = []
for f in sorted(glob.glob(os.path.join(SRC, 'Http/Api/V1/*/*/*Controller.php'))):
    rel = os.path.relpath(f, os.path.join(SRC, 'Http/Api/V1'))
    parts = rel.split(os.sep)
    if len(parts) != 3:
        continue
    module_dir, kind_dir, fn = parts
    if kind_dir not in ('Dict', 'Vch', 'Rpt', 'Proc'):
        continue
    module = module_dir.lower()
    kind = kind_dir.lower()
    slug = fn[:-len('Controller.php')].lower()
    route = f'{module}.{kind}.{slug}'
    endpoint = f'/{module}/{kind}/{slug}'

    chain = parent_file(f)
    srcs = [s for _, s in chain]
    all_src = '\n'.join(srcs)

    methods = set()
    for s in srcs:
        methods |= set(re.findall(r'function\s+(\w+)\s*\(', s))

    # Bộ lọc chỉ lấy từ `index()` — tham số của `store()`/`update()` là dữ liệu
    # GHI, API GET không nhận. Trước đây gom hết cả file nên metadata sinh ra
    # tham số lọc mà API bỏ qua (vd `details` của codmbom, `ma_kho` của proc).
    index_body = ''
    for s in srcs:
        mi = re.search(r'function\s+index\s*\(.*?\n    \}', s, re.S)
        if mi:
            index_body = mi.group(0)
            break
    accepts_all = 'request->except' in index_body
    index_keys = set(re.findall(
        r"'([a-zA-Z0-9_]+)'\s*=>\s*\[\s*'(?:nullable|required|sometimes)", index_body
    ))
    index_keys |= set(re.findall(
        r"\$request->(?:query|input|get)\(\s*['\"]([a-zA-Z0-9_]+)['\"]", index_body
    ))

    # Parameter của show() (hoặc details()) -> tên field id
    #
    # Màn chỉ có `details()` mà không có `show()` (vd ca.vch.cavchca1) thì id
    # nằm ở tham số của `details()`. Thiếu nhánh này, code lấy field đầu của
    # Resource (`stt_rec0`) — SAI, route là `/cavchca1/{stt_rec}/details`.
    id_field = None
    m = re.search(r'function\s+show\s*\(([^)]*)\)', all_src, re.S)
    if m:
        params = re.findall(r'\$(\w+)', m.group(1))
        # bỏ Request/Query params nếu có (kiểu không phải string)
        pm = re.search(r'string\s+\$(\w+)', m.group(1))
        if pm:
            id_field = snake(pm.group(1))
        elif params:
            id_field = snake(params[0])
    else:
        md = re.search(r'function\s+details\s*\(([^)]*)\)', all_src, re.S)
        if md:
            pm = re.search(r'string\s+\$(\w+)', md.group(1))
            if pm:
                id_field = snake(pm.group(1))

    # fields từ Resource
    fields = []
    res_files = []
    for s in srcs:
        for fq in parse_imports(s).values():
            if fq.startswith('Diepxuan\\Catalog\\Http\\Resources\\V1\\') and fq.endswith('Resource'):
                rf = FQ_TO_FILE.get(fq)
                if rf and rf not in res_files:
                    res_files.append(rf)
    for rf in res_files:
        rs = open(rf, encoding='utf-8', errors='ignore').read()
        # tìm return [ ... ]; đầu tiên trong toArray
        ta = re.search(r'function\s+toArray\s*\([^)]*\)\s*(?::\s*\w+)?\s*\{(.*?)\n    \}', rs, re.S)
        if ta:
            body = ta.group(1)
            ret = re.search(r'return\s*\[(.*?)\];', body, re.S)
            if ret:
                for k in re.findall(r"'([a-zA-Z0-9_]+)'\s*=>", ret.group(1)):
                    if k not in fields:
                        fields.append(k)
    if not id_field and fields:
        id_field = fields[0]

    # Query + filters
    q_files = []
    for s in srcs:
        for fq in parse_imports(s).values():
            if fq.startswith('Diepxuan\\Catalog\\Queries\\') and fq.endswith('Query'):
                qf = FQ_TO_FILE.get(fq)
                if qf and qf not in q_files:
                    q_files.append(qf)
    filters = []
    qs_all = []
    for qf in q_files:
        qs = open(qf, encoding='utf-8', errors='ignore').read()
        qs_all.append(qs)
        for k in re.findall(r"\$q\[\s*['\"]([a-zA-Z0-9_]+)['\"]\s*\]", qs):
            if k not in filters:
                filters.append(k)
        for k in re.findall(r"val\(\$q,\s*['\"]([a-zA-Z0-9_]+)['\"]", qs):
            if k not in filters:
                filters.append(k)
        for k in re.findall(r"\$q\[\s*['\"]([a-zA-Z0-9_]+)['\"]\s*\]\s*\?\?", qs):
            if k not in filters:
                filters.append(k)
    # tham số GET của `index()` (search, ...) — KHÔNG lấy tham số của
    # `store()`/`update()`; `index()` không nhận thì UI lọc cũng vô tác dụng.
    for k in sorted(index_keys):
        if k not in filters:
            filters.append(k)
    if accepts_all:
        # Controller chuyển nguyên query sang Query (`request->except`) —
        # mọi khoá Query biết đều là tham số GET hợp lệ.
        for k in re.findall(r"\$q\[\s*['\"]([a-zA-Z0-9_]+)['\"]\s*\]", '\n'.join(qs_all)):
            if k not in filters:
                filters.append(k)
    else:
        # Bỏ khoá Query mà `index()` không nhận (không gửi thì API bỏ qua).
        filters = [k for k in filters if k in index_keys]
    filters = [k for k in filters if k not in ('page', 'per_page', 'ma_cty')]
    # search đứng đầu nếu có
    if 'search' in filters:
        filters.remove('search')
        filters.insert(0, 'search')

    has_show = 'show' in methods
    has_details = False
    for s in srcs:
        m2 = re.search(r"const\s+SUB_RESOURCES\s*=\s*\[(.*?)\]", s, re.S)
        if m2 and 'details' in m2.group(1):
            has_details = True
            break

    screens.append({
        'route': route, 'endpoint': endpoint, 'kind': kind, 'module': module,
        'slug': slug, 'idField': id_field or '', 'hasShow': has_show,
        'hasDetails': has_details, 'writable': any(x in methods for x in ('store', 'update', 'destroy')),
        'fields': fields, 'filters': filters,
    })


def resolve_label(kind, key, module):
    key = key.lower()
    if kind == 'filter':
        m = filter_labels_mod.get(module, {}).get(key)
        b = best(m)
        if b:
            return b
        return best(filter_labels_global.get(key, {}))
    m = field_labels_mod.get(module, {}).get(key)
    b = best(m)
    if b:
        return b
    return best(field_labels_global.get(key, {}))


def resolve_options(key, module):
    c = options_mod.get(module, {}).get(key.lower(), {}) or options_global.get(key.lower(), {})
    return sorted(c.keys(), key=lambda kv: -c[kv])[:20]


# gom nhãn cần thiết
all_filter_keys = sorted({k for s in screens for k in s['filters']})
all_field_keys = sorted({k for s in screens for k in s['fields']} |
                        {k for k in list(field_labels_global.keys())})
modules = sorted({s['module'] for s in screens})


def esc(s):
    return s.replace('\\', '\\\\').replace('"', '\\"')


out = []
out.append('''/**
 * PortalScreens.generated.swift — TỰ SINH, KHÔNG SỬA TAY.
 *
 * Nguồn: scripts/gen_portal_meta.py đọc repo Portal (../portal).
 * Sinh lại: python3 scripts/gen_portal_meta.py
 *
 * Mỗi màn hình tương ứng một controller API V1 của Portal:
 *   route    = {module}.{kind}.{slug}  (khớp portal.route của menu)
 *   endpoint = /{module}/{kind}/{slug}
 *
 * Định dạng bảng (phân tách bằng \\t, mỗi dòng một mục):
 *   SCREEN  route  endpoint  kind  idField  hasShow  hasDetails  writable  fields  filters
 *   FILTER  module key  nhãn        (module = "*" là mặc định toàn cục)
 *   OPTION  module key  value  nhãn
 *   FIELD   module key  nhãn        (module = "*" là mặc định toàn cục)
 *
 * kind: dict | vch | rpt | proc
 */

import Foundation

struct PortalFilterOption: Hashable {
    let value: String
    let label: String
}

struct PortalScreenMeta: Hashable {
    let route: String
    let endpoint: String
    let kind: String
    let idField: String?
    let hasShow: Bool
    let hasDetails: Bool
    let writable: Bool
    /// Thứ tự field của Resource (nếu Portal khai báo tường minh).
    let fields: [String]
    /// Các tham số lọc API chấp nhận (không gồm page/per_page/ma_cty).
    let filters: [String]

    var module: String { String(route.split(separator: ".").first ?? "") }
}

''')

out.append('private let portalScreenTable = """')
for s in screens:
    line = '\t'.join([
        'SCREEN', s['route'], s['endpoint'], s['kind'], s['idField'],
        '1' if s['hasShow'] else '0',
        '1' if s['hasDetails'] else '0',
        '1' if s['writable'] else '0',
        ','.join(s['fields']),
        ','.join(s['filters']),
    ])
    out.append(line)
for module in modules:
    for key in sorted(filter_labels_mod.get(module, {})):
        lab = resolve_label('filter', key, module)
        if lab:
            out.append('\t'.join(['FILTER', module, key, lab]))
for key in all_filter_keys:
    lab = best(filter_labels_global.get(key, {}))
    if lab:
        out.append('\t'.join(['FILTER', '*', key, lab]))
for module in modules:
    for key in sorted(field_labels_mod.get(module, {})):
        lab = resolve_label('field', key, module)
        if lab:
            out.append('\t'.join(['FIELD', module, key, lab]))
for key in all_field_keys:
    lab = best(field_labels_global.get(key, {}))
    if lab:
        out.append('\t'.join(['FIELD', '*', key, lab]))
for module in ['*'] + modules:
    opts = options_mod.get(module, {}) if module != '*' else options_global
    for key in sorted(opts):
        for (val, lab) in sorted(opts[key].keys()):
            out.append('\t'.join(['OPTION', module, key, val, lab]))
out.append('"""')
out.append('''
/// Bảng metadata màn hình — parse một lần lúc khởi động.
enum PortalScreens {
    private static let parsed: Parsed = {
        var screens: [String: PortalScreenMeta] = [:]
        var filterLabels: [String: [String: String]] = [:]
        var fieldLabels: [String: [String: String]] = [:]
        var options: [String: [String: [PortalFilterOption]]] = [:]

        for rawLine in portalScreenTable.split(separator: "\\n", omittingEmptySubsequences: true) {
            let cols = rawLine.split(separator: "\\t", omittingEmptySubsequences: false).map(String.init)
            guard let tag = cols.first else { continue }
            switch tag {
            case "SCREEN":
                guard cols.count >= 10 else { continue }
                let meta = PortalScreenMeta(
                    route: cols[1],
                    endpoint: cols[2],
                    kind: cols[3],
                    idField: cols[4].isEmpty ? nil : cols[4],
                    hasShow: cols[5] == "1",
                    hasDetails: cols[6] == "1",
                    writable: cols[7] == "1",
                    fields: cols[8].isEmpty ? [] : cols[8].split(separator: ",").map(String.init),
                    filters: cols[9].isEmpty ? [] : cols[9].split(separator: ",").map(String.init)
                )
                screens[meta.route] = meta
            case "FILTER":
                guard cols.count >= 4 else { continue }
                filterLabels[cols[1], default: [:]][cols[2]] = cols[3]
            case "FIELD":
                guard cols.count >= 4 else { continue }
                fieldLabels[cols[1], default: [:]][cols[2]] = cols[3]
            case "OPTION":
                guard cols.count >= 5 else { continue }
                options[cols[1], default: [:]][cols[2], default: []].append(
                    PortalFilterOption(value: cols[3], label: cols[4])
                )
            default:
                break
            }
        }

        // Bỏ trùng option (giữ thứ tự)
        for scope in options.keys {
            guard var scopeOptions = options[scope] else { continue }
            for key in scopeOptions.keys {
                var seen = Set<String>()
                scopeOptions[key] = (scopeOptions[key] ?? []).filter {
                    seen.insert($0.value).inserted
                }
            }
            options[scope] = scopeOptions
        }

        return Parsed(screens: screens, filterLabels: filterLabels, fieldLabels: fieldLabels, options: options)
    }()

    private struct Parsed {
        let screens: [String: PortalScreenMeta]
        let filterLabels: [String: [String: String]]
        let fieldLabels: [String: [String: String]]
        let options: [String: [String: [PortalFilterOption]]]
    }

    static var all: [String: PortalScreenMeta] { parsed.screens }
    static var count: Int { parsed.screens.count }

    /// Metadata màn hình theo `portal.route` của menu (vd `in.dict.indmkho`).
    static func meta(route: String) -> PortalScreenMeta? { parsed.screens[route] }

    /// Nhãn tiếng Việt của một field/cột — lấy từ view Portal, fallback tên cột thô.
    static func fieldLabel(_ key: String, module: String? = nil) -> String {
        let k = key.lowercased()
        if let m = module, let label = parsed.fieldLabels[m]?[k] { return label }
        return parsed.fieldLabels["*"]?[k] ?? key
    }

    /// Nhãn tiếng Việt của tham số lọc — lấy từ form lọc Portal, fallback tên tham số.
    static func filterLabel(_ key: String, module: String? = nil) -> String {
        let k = key.lowercased()
        if let m = module, let label = parsed.filterLabels[m]?[k] { return label }
        return parsed.filterLabels["*"]?[k] ?? key
    }

    /// Lựa chọn cố định cho tham số lọc (checkbox/select trong Portal).
    static func filterOptions(_ key: String, module: String? = nil) -> [PortalFilterOption] {
        let k = key.lowercased()
        if let m = module, let opts = parsed.options[m]?[k], !opts.isEmpty { return opts }
        return parsed.options["*"]?[k] ?? []
    }
}
''')

target = os.path.join(APP_ROOT, 'PortalApp', 'Core', 'PortalScreens.generated.swift')
open(target, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print(f'Đã sinh {target}')
print(f'  {len(screens)} màn hình, {len(all_filter_keys)} khoá lọc, {len(all_field_keys)} khoá field')
