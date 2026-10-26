/// 目录列表中的一个条目（文件或子目录）。
/// 字段对应 API v2 `GET /api/list` 返回的 items 元素（见 docs/api-v2.md）。
class File {
  const File({
    required this.name,
    required this.isDirectory,
    this.size,
    this.modifiedAt,
  });

  /// 条目名，Unicode 原样。
  final String name;

  /// 是否为目录。
  final bool isDirectory;

  /// 文件字节数；目录为 null。
  final int? size;

  /// 最后修改时间；缺省为 null。
  final DateTime? modifiedAt;
}
