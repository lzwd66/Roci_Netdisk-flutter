import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:net_disk/models/transfer_task.dart';

/// 应用自定义的图片图标。
class AppIcons {
  const AppIcons._();

  static const _static = {
    TransferStatus.success: 'assets/status/success.svg',
    TransferStatus.failed: 'assets/status/failed.svg',
    TransferStatus.canceled: 'assets/status/canceled.svg',
  };

  /// 返回 [status] 对应的图标资源路径；downloading / uploading 复用 downloading_* 帧图。
  static String transferStatus(TransferStatus status, {int frame = 0}) =>
      _static[status] ??
          'assets/status/downloading_${frame % 15}.svg';
}

/// 下载/上传状态图标：downloading 播放逐帧动画，uploading 旋转 180° 复用，其余显示静态图。
class TransferStatusIcon extends StatelessWidget {
  const TransferStatusIcon({
    super.key,
    required this.status,
    this.size = 24,
  });

  final TransferStatus status;
  final double size;

  /// 15 帧 × 33ms ≈ 500ms 一轮，约 30fps。用 broadcast 让所有图标共享同一时间轴。
  static final Stream<int> _frames = Stream.periodic(
    const Duration(milliseconds: 33),
        (i) => i % 15,
  ).asBroadcastStream();

  static Widget _image(String path, double size) =>
      SvgPicture.asset(path, width: size, height: size, fit: BoxFit.contain);

  @override
  Widget build(BuildContext context) {
    final animating = status == TransferStatus.downloading ||
        status == TransferStatus.uploading;
    if (!animating) {
      return _image(AppIcons.transferStatus(status), size);
    }

    // 不可见（TickerMode 关闭）时不建 StreamBuilder：广播流没有订阅者时
    // 源 Timer 会自动 cancel，页面切走 / 被覆盖期间不消耗任何帧和事件。
    if (!TickerMode.of(context)) {
      return _image(AppIcons.transferStatus(status, frame: 0), size);
    }

    return StreamBuilder<int>(
      stream: _frames,
      builder: (_, snap) {
        final img = _image(
          AppIcons.transferStatus(TransferStatus.downloading,
              frame: snap.data ?? 0),
          size,
        );
        return status == TransferStatus.uploading
            ? RotatedBox(quarterTurns: 2, child: img)
            : img;
      },
    );
  }
}
