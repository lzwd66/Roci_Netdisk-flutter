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

  static const String defaultIcon = 'assets/file_icons/file.svg';

  /* 专用 SVG 资源齐备后，再启用这些扩展名映射。
  static const _mapping = {
    // 文档
    'pdf': 'assets/file_icons/pdf.svg',
    'doc': 'assets/file_icons/doc.svg',
    'docx': 'assets/file_icons/doc.svg',
    'ppt': 'assets/file_icons/ppt.svg',
    'pptx': 'assets/file_icons/ppt.svg',
    'xls': 'assets/file_icons/xls.svg',
    'xlsx': 'assets/file_icons/xls.svg',

    'md': 'assets/file_icons/md.svg',
    'csv': 'assets/file_icons/xls.svg',
    // 图片
    'png': 'assets/file_icons/image.svg',
    'jpg': 'assets/file_icons/image.svg',
    'jpeg': 'assets/file_icons/image.svg',
    'gif': 'assets/file_icons/image.svg',
    'webp': 'assets/file_icons/image.svg',
    // 音视频
    'mp3': 'assets/file_icons/audio.svg',
    'wav': 'assets/file_icons/audio.svg',
    'ogg': 'assets/file_icons/audio.svg',
    'mp4': 'assets/file_icons/video.svg',
    'mkv': 'assets/file_icons/video.svg',
    // 压缩包
    'zip': 'assets/file_icons/archive_zip.svg',
    'tar': 'assets/file_icons/archive_tar.svg',
    'rar': 'assets/file_icons/archive_rar.svg',
    '7z': 'assets/file_icons/archive_7z.svg',
    // 代码
    'dart': 'assets/file_icons/dart.svg',
    'js': 'assets/file_icons/js.svg',
    'html': 'assets/file_icons/html.svg',
    'cpp': 'assets/file_icons/cpp.svg',
    'java': 'assets/file_icons/coffee.svg',
    // 私货
    'pez': 'assets/file_icons/chart_phigros.svg',
    'aff': 'assets/file_icons/chart_file_arcaea.svg',
    'adx': 'assets/file_icons/chart_awmc.svg',
  };
  */

  static String extensionOfFilename(String filename) {
    final dotIdx = filename.lastIndexOf('.');
    if (dotIdx < 0 || dotIdx == filename.length - 1) {
      return '';
    }
    return filename.substring(dotIdx + 1);
  }

  static String icon(String filename) {
    final ext = extensionOfFilename(filename);
    /* before finishing the icons, use file.svg to hold place
    return _mapping[
      ext.toLowerCase()
    ] ?? defaultIcon;
    */
    return defaultIcon;
  }
}