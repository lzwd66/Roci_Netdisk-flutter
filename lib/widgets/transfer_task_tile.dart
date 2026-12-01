import 'package:flutter/material.dart';

import 'package:net_disk/theme/app_styles.dart';

/// 下载/上传列表共用的任务行。
/// 下载独有的图标、状态文案、按钮由调用方传入；
/// 这里只负责 48px 行高、leading/title/subtitle/trailing、进度条和长按。
class TransferTaskTile extends StatelessWidget {
  const TransferTaskTile({
    super.key,
    required this.fileName,
    required this.subtitle,
    required this.leading,
    required this.showProgress,
    this.progress,
    this.trailing,
    this.subtitleColor,
    this.onLongPress,
  });

  final String fileName;
  final String subtitle;
  final Widget leading;
  final bool showProgress;
  final double? progress;
  final Widget? trailing;
  final Color? subtitleColor;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            subtitleTextStyle: AppStyles.listSubtitle(
              context,
              color: subtitleColor,
            ),
            leading: leading,
            title: Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: trailing,
            onLongPress: onLongPress,
          ),
        ),
        if (showProgress) LinearProgressIndicator(value: progress),
      ],
    );
  }
}
