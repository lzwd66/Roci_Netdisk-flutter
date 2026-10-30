import 'package:flutter/material.dart';

import 'package:net_disk/models/download_task.dart';

/// 应用自定义的图片图标。
/// 类名不叫 Icons，是为了避免和 Material 自带的 Icons 重名。
class AppIcons {
  const AppIcons._();

  /// 下载中动画的总帧数：downloading_0.png ~ downloading_14.png。
  static const int downloadingFrameCount = 15;

  /// 返回 [status] 对应的图标资源路径。
  /// [frame] 只在 [DownloadStatus.downloading] 时生效，超出范围会自动取模。
  static String downloadStatus(DownloadStatus status, {int frame = 0}) {
    switch (status) {
      case DownloadStatus.downloading:
        final index = frame % downloadingFrameCount;
        return 'assets/status/downloading_$index.png';
      case DownloadStatus.success:
        return 'assets/status/complete.png';
      case DownloadStatus.failed:
        return 'assets/status/failed.png';
      case DownloadStatus.canceled:
        return 'assets/status/canceled.png';
    }
  }
}

/// 下载状态图标：下载中播放逐帧动画，其余状态显示静态图片。
class DownloadStatusIcon extends StatelessWidget {
  const DownloadStatusIcon({
    super.key,
    required this.status,
    this.size = 24,
  });

  final DownloadStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (status == DownloadStatus.downloading) {
      return _DownloadingIcon(size: size);
    }
    return Image.asset(
      AppIcons.downloadStatus(status),
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// 逐帧播放 downloading_0 ~ downloading_14。
/// 15 帧、1 秒两轮 → 一轮 500ms，约 30fps。
class _DownloadingIcon extends StatefulWidget {
  const _DownloadingIcon({required this.size});

  final double size;

  @override
  State<_DownloadingIcon> createState() => _DownloadingIconState();
}

class _DownloadingIconState extends State<_DownloadingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // value 在 0~1 之间循环，乘帧数取整得到当前帧号。
        final frame = (_controller.value * AppIcons.downloadingFrameCount)
                .floor() %
            AppIcons.downloadingFrameCount;
        return Image.asset(
          AppIcons.downloadStatus(DownloadStatus.downloading, frame: frame),
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
        );
      },
    );
  }
}
