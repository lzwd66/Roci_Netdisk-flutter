/// 目录列表中的一个条目（文件或子目录）。
/// 字段对应目录列表接口返回的条目；具体契约以最终版 API 文档为准。
class File {
  const File({
    required this.name,
    required this.isDirectory,
    this.size,
    this.modifiedAt,
  });

  /// 把 `/api/list` 返回的单个 item 转成 [File]。
  factory File.fromJson(Map<String, dynamic> json) {
    final type = json['type'];
    final modifiedAt = json['modifiedAt'];

    return File(
      name: json['name'] as String,
      isDirectory: type == 'directory',
      size: type == 'directory' ? null : json['size'] as int?,
      modifiedAt: DateTime.tryParse(modifiedAt),
    );
  }

  /// 条目名，Unicode 原样。
  final String name;

  /// 是否为目录。
  final bool isDirectory;

  /// 文件字节数；目录为 null。
  final int? size;

  /// 最后修改时间；缺省为 null。
  final DateTime? modifiedAt;
}
