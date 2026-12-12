/**
 * so/dict/ardmkh — khớp `portal.route = "so.dict.ardmkh"`.
 *
 * Màn hình dùng chung `DictListScreen`; khác nhau chỉ ở config.
 * KHÔNG viết UI riêng — sửa `DictListScreen` là sửa cả 11 danh mục.
 */

import { DictListScreen } from '@/screens/DictListScreen';
import { findDictConfig } from '@/api/dictConfigs';

const config = findDictConfig('so.dict.ardmkh');

export default function Screen() {
  if (!config) {
    return null;
  }

  return <DictListScreen config={config} />;
}
