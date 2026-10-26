/// 目录列表中的一个条目（文件或子目录）。
/// 字段对应目录列表接口返回的条目；具体契约以最终版 API 文档为准。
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
