/// 文件名工具：按扩展名查图标资源，或提取扩展名。
///
/// 1. extension to icon
/// usage: Filename.icon('2.aff') -> return 'assets/file_icons/chart"
/// unregistered extension will return 'assets/file_icons/file'
///
/// 2. extract extensions
/// usage: Filename.extensionOfFilename('2.aff') -> return 'aff'
/// if no '.' char in String [filename] or is the last char of [filename], return ''
class Filename {
  const Filename._();

  static const String defaultIcon = 'assets/file_icons/file.png';

  static const Map<String, String> _mapping = {
    // 文档
    'pdf': 'assets/file_icons/pdf.png',
    'doc': 'assets/file_icons/doc.png',
    'docx': 'assets/file_icons/doc.png',
    'ppt': 'assets/file_icons/ppt.png',
    'pptx': 'assets/file_icons/ppt.png',
    'xls': 'assets/file_icons/xls.png',
    'xlsx': 'assets/file_icons/xls.png',

    'md': 'assets/file_icons/md.png',
    'csv': 'assets/file_icons/xls.png',
    // 图片
    'png': 'assets/file_icons/image.png',
    'jpg': 'assets/file_icons/image.png',
    'jpeg': 'assets/file_icons/image.png',
    'gif': 'assets/file_icons/image.png',
    'webp': 'assets/file_icons/image.png',
    // 音视频
    'mp3': 'assets/file_icons/audio.png',
    'wav': 'assets/file_icons/audio.png',
    'ogg': 'assets/file_icons/audio.png',
    'mp4': 'assets/file_icons/video.png',
    'mkv': 'assets/file_icons/video.png',
    // 压缩包
    'zip': 'assets/file_icons/archive_zip.png',
    'tar': 'assets/file_icons/archive_tar.png',
    'rar': 'assets/file_icons/archive_rar.png',
    '7z': 'assets/file_icons/archive_7z.png',
    // 代码
    'dart': 'assets/file_icons/dart.png',
    'js': 'assets/file_icons/js.png',
    'html': 'assets/file_icons/html.png',
    'cpp': 'assets/file_icons/cpp.png',
    'java': 'assets/file_icons/coffee.png',
    // 私货
    'pez': 'assets/file_icons/chart_phigros.png',
    'aff': 'assets/file_icons/chart_file_arcaea.png',
    'adx': 'assets/file_icons/chart_awmc.png',
  };

  static String extensionOfFilename(String filename) {
    final dotIdx = filename.lastIndexOf('.');
    if (dotIdx < 0 || dotIdx == filename.length - 1) {
      return '';
    }
    return filename.substring(dotIdx + 1);
  }

  static String icon(String filename) {
    final ext = extensionOfFilename(filename);
    /* before finishing the icons, use folder.png to hold place
    return _mapping[
      ext.toLowerCase()
    ] ?? defaultIcon;
    */
    return defaultIcon;
  }
}