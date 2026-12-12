/**
 * Route /menu — xem cây menu toàn màn hình.
 *
 * Ngăn kéo (drawer) đã hiển thị menu, route này giữ lại cho trường hợp cần
 * xem đầy đủ trên màn hình hẹp hoặc deep link trực tiếp.
 *
 * Logic hiển thị nằm trong `MenuTree` để drawer và route dùng CHUNG một
 * nguồn — không lặp code, không lệch hành vi.
 */

import { StyleSheet } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { MenuTree } from '@/components/menu/MenuTree';
import { colors } from '@/tokens';

export default function MenuScreen() {
  return (
    // `SafeAreaView` BẮT BUỘC: đây là màn hình đầy đủ, không có thanh điều
    // hướng nào che. Thiếu nó, tiêu đề "Menu" và ô tìm kiếm bị tai thỏ che.
    <SafeAreaView style={styles.safe}>
      <MenuTree variant="screen" />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
});
