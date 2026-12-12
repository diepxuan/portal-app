/**
 * po/dict/podmcp — khớp `portal.route = "po.dict.podmcp"`.
 *
 * Màn hình dùng chung `DictListScreen`; khác nhau chỉ ở config.
 * KHÔNG viết UI riêng — sửa `DictListScreen` là sửa cả 11 danh mục.
 */

import { DictListScreen } from '@/screens/DictListScreen';
import { findDictConfig } from '@/api/dictConfigs';

const config = findDictConfig('po.dict.podmcp');

export default function Screen() {
  if (!config) {
    return null;
  }

  return <DictListScreen config={config} />;
}
