/**
 * so/dict/ardmnhkh — khớp `portal.route = "so.dict.ardmnhkh"`.
 *
 * Màn hình dùng chung `DictListScreen`; khác nhau chỉ ở config.
 * KHÔNG viết UI riêng — sửa `DictListScreen` là sửa cả 11 danh mục.
 */

import { DictListScreen } from '@/screens/DictListScreen';
import { findDictConfig } from '@/api/dictConfigs';

const config = findDictConfig('so.dict.ardmnhkh');

export default function Screen() {
  if (!config) {
    return null;
  }

  return <DictListScreen config={config} />;
}
