import 'package:flutter/material.dart';

/// 下载/上传列表共用的列表壳：
/// - 监听 manager 的 ChangeNotifier；
/// - 没有任务时显示统一空状态；
/// - 有任务时构建 ListView。
///
/// 上传列表以后只需要提供 UploadManager、空状态文案和单项 builder。
class TransferTaskList<T> extends StatelessWidget {
  const TransferTaskList({
    super.key,
    required this.listenable,
    required this.tasks,
    required this.emptyIcon,
    required this.emptyText,
    required this.itemBuilder,
  });

  final Listenable listenable;
  final List<T> Function() tasks;
  final IconData emptyIcon;
  final String emptyText;
  final Widget Function(BuildContext context, T task) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final items = tasks();
        if (items.isEmpty) {
          return TransferEmptyView(icon: emptyIcon, text: emptyText);
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => itemBuilder(context, items[index]),
        );
      },
    );
  }
}

/// 下载/上传列表共用的空状态。
class TransferEmptyView extends StatelessWidget {
  const TransferEmptyView({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
