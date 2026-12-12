/**
 * Lưu token an toàn theo nền tảng.
 *
 * Vì sao cần lớp bọc này:
 * - iOS/Android: expo-secure-store dùng Keychain / Keystore — đúng chuẩn cho token.
 * - Web: `expo-secure-store` export object RỖNG (xem ExpoSecureStore.web.js), nên
 *   `SecureStore.setItemAsync` sẽ gọi hàm không tồn tại và crash. Đã kiểm chứng
 *   bằng source thật, không phải suy đoán.
 *
 * Trên web trình duyệt không có vùng lưu trữ mã hoá tương đương Keychain, nên dùng
 * localStorage và chấp nhận rủi ro thấp hơn (token vẫn cần HTTPS). Đây là lựa chọn
 * có ý thức, không phải bỏ qua bảo mật.
 */

import { Platform } from 'react-native';

/**
 * KHÔNG import tĩnh `expo-secure-store` — giống `expo-sqlite`, nó ném lỗi NGAY
 * KHI NẠP MODULE (`requireNativeModule('ExpoSecureStore')`), chưa cần gọi hàm.
 *
 * File này thuộc chuỗi nạp lúc khởi động (useAuth -> tokenStorage) nên import
 * tĩnh = app tắt ngay khi mở nếu bản build thiếu native code.
 *
 * Nạp động trong hàm, cache lại; thiếu thì coi như không có token (đăng xuất).
 */
type SecureStoreModule = typeof import('expo-secure-store');

let secureStore: SecureStoreModule | null = null;
let loadFailed = false;

async function loadSecureStore(): Promise<SecureStoreModule | null> {
  if (secureStore) {
    return secureStore;
  }

  if (loadFailed) {
    return null;
  }

  try {
    secureStore = await import('expo-secure-store');

    return secureStore;
  } catch {
    loadFailed = true;

    return null;
  }
}

const WEB_PREFIX = 'portal_app:';

async function webGet(key: string): Promise<string | null> {
  if (typeof localStorage === 'undefined') {
    return null;
  }
  return localStorage.getItem(WEB_PREFIX + key);
}

async function webSet(key: string, value: string): Promise<void> {
  if (typeof localStorage === 'undefined') {
    return;
  }
  localStorage.setItem(WEB_PREFIX + key, value);
}

async function webDelete(key: string): Promise<void> {
  if (typeof localStorage === 'undefined') {
    return;
  }
  localStorage.removeItem(WEB_PREFIX + key);
}

export async function getItem(key: string): Promise<string | null> {
  if (Platform.OS === 'web') {
    return webGet(key);
  }

  const store = await loadSecureStore();

  if (!store) {
    // Không có Keychain (bản build thiếu native code) → coi như chưa đăng nhập,
    // KHÔNG crash. Người dùng chỉ cần đăng nhập lại.
    return null;
  }

  return store.getItemAsync(key);
}

export async function setItem(key: string, value: string): Promise<void> {
  if (Platform.OS === 'web') {
    await webSet(key, value);
    return;
  }

  const store = await loadSecureStore();

  if (!store) {
    return;
  }

  await store.setItemAsync(key, value);
}

export async function deleteItem(key: string): Promise<void> {
  if (Platform.OS === 'web') {
    await webDelete(key);
    return;
  }

  const store = await loadSecureStore();

  if (!store) {
    return;
  }

  await store.deleteItemAsync(key);
}
