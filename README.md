# net_disk

Flutter 实现的局域网文件共享 Android 客户端。目标功能：目录浏览、文件上传、文件下载、文件夹打包下载。

## 当前状态

- 目录浏览已接入真实 `GET /api/list`（当前接口草案）。
- 固定服务器地址 `http://172.23.229.126:5000` 与 dio 客户端已配置；文件上传尚未接入。
- 单文件下载已接入：点击文件先弹确认框，确认后任务进入传输页下载 tab，显示进度，支持取消/失败重试；打开/分享尚未实现。
- 文件夹打包下载已接入：长按文件夹先弹确认框，确认后作为 ZIP 任务进入传输页，复用下载任务的进度、取消和重试。
- 下载任务只保存在内存中，应用重启后清空；文件保存在 Download 目录。
- 下载目录当前是 path_provider 的应用专属 Download（`Android/data/<包名>/files/Download`）；写入系统公共 Download 需要 MediaStore/SAF，暂未实现。
- 主页提供任务页入口；下载任务列表已接入，上传 tab 仍为空状态。
- 后端可直接对接的稳定端点：`GET /download/<path>`、`GET /download_folder/<path>`。
- `GET /api/list` 已按当前草案接入；最终契约变化时需要同步调整。
- `POST /api/upload` 待实现。
- `docs/api-v2.md` 是接口草案，不是最终契约。
- 资源目录 `assets/` 由项目所有者自行维护，不属于当前开发路线。

## 代码结构

- `lib/main.dart`：应用入口。
- `lib/app.dart`：全局主题与应用根组件。
- `lib/data/api_client.dart`：固定服务器地址与 Dio 配置。
- `lib/models/file.dart`：目录条目模型与 JSON 解析。
- `lib/data/file_repository.dart`：目录数据访问，调用 `/api/list`。
- `lib/data/download_service.dart`：单文件与文件夹 ZIP 下载、保存目录。
- `lib/data/download_manager.dart`：下载任务共享状态与进度。
- `lib/models/download_task.dart`：下载任务模型（含文件/文件夹标记）。
- `lib/pages/home_page.dart`：主页与任务页入口。
- `lib/pages/transfer_page.dart`：下载任务列表（文件/ZIP）与上传空状态。
- `lib/pages/main_shell.dart`：底部导航与顶层页面切换。
- `lib/pages/file_list_page.dart`：目录列表、文件下载、长按文件夹打包下载。
- `lib/utils/filename.dart`：文件名与图标路径工具。
- `lib/utils/icons.dart`：下载状态图标与逐帧动画。
- `test/widget_test.dart`：页面 Widget 测试。
- `test/api_client_test.dart`：ApiClient 配置测试。

## 运行

```bash
flutter pub get
flutter run
```

Android 模拟器访问宿主机服务使用 `10.0.2.2`；真机使用电脑的局域网 IP。

## 文档

- `docs/api-v2.md`：接口草案（非最终稿）。
- `docs/roadmap.md`：阶段与 Commit 规划。
