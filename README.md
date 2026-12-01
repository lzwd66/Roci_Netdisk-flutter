# net_disk

Flutter 实现的局域网文件共享 Android 客户端。目标功能：目录浏览、文件上传、文件下载、文件夹打包下载。

## 当前状态

- 目录浏览已接入真实 `GET /api/list`（当前接口草案）。
- 固定服务器地址 `http://172.23.229.126:5000` 与 dio 客户端已配置。
- 设置页支持“跟随系统 / 浅色 / 深色”三档主题，选择通过 `shared_preferences` 持久化。
- 文件上传已接入：文件页 AppBar 上传按钮选择本地文件，上传到当前目录；传输页上传 tab 显示进度、取消、失败重试和长按删除记录。
- 上传成功后直接使用服务端返回的 `path` 拼接 `/download/<path>` 直链，并通过 Flutter 的 `Clipboard.setData` 复制到剪贴板。
- 支持从其他应用分享/打开文件到本应用：处理 SEND、SEND_MULTIPLE、VIEW，文件逐个上传到根目录；纯文字分享会被忽略；不需要存储权限。
- 上传记录持久化到应用支持目录的 `upload_tasks.json`，下次启动恢复；本地文件路径来自 file_picker 缓存，重启后重试可能失效。
- 单文件下载已接入：点击文件先弹确认框，确认后任务进入传输页下载 tab，显示进度，支持取消/失败重试；打开/分享尚未实现。
- 文件夹打包下载已接入：长按文件夹先弹确认框，确认后作为 ZIP 任务进入传输页，复用下载任务的进度、取消和重试。
- 下载记录持久化到应用支持目录的 `download_tasks.json`，下次启动恢复；按创建顺序保存，界面仍是最新任务在上。
- 长按任务可删除已结束的下载/上传记录（不会删除 Download 文件）；传输中的任务需要先取消。
- 文件保存在 Download 目录。
- 下载目录当前是 path_provider 的应用专属 Download（`Android/data/<包名>/files/Download`）；写入系统公共 Download 需要 MediaStore/SAF，暂未实现。
- 主页提供任务页入口；下载和上传任务列表都已接入。
- 后端可直接对接的稳定端点：`GET /download/<path>`、`GET /download_folder/<path>`。
- `GET /api/list` 已按当前草案接入；最终契约变化时需要同步调整。
- `POST /api/upload` 已按当前草案接入。
- `docs/api-v2.md` 是接口草案，不是最终契约。
- 资源目录 `assets/` 由项目所有者自行维护，不属于当前开发路线。

## 代码结构

- `lib/main.dart`：应用入口。
- `lib/app.dart`：全局主题与应用根组件。
- `lib/data/api_client.dart`：固定服务器地址与 Dio 配置。
- `lib/models/file.dart`：目录条目模型与 JSON 解析。
- `lib/data/file_repository.dart`：目录数据访问，调用 `/api/list`。
- `lib/data/download_service.dart`：单文件与文件夹 ZIP 下载、保存目录。
- `lib/data/download_manager.dart`：下载任务共享状态、持久化和记录删除。
- `lib/models/transfer_task.dart`：下载/上传公共字段、状态和 JSON 序列化。
- `lib/models/download_task.dart`：下载任务子类（远端路径、文件夹标记、保存路径）。
- `lib/data/upload_service.dart`：单文件 multipart 上传与错误映射。
- `lib/data/upload_manager.dart`：上传任务共享状态、持久化和记录删除。
- `lib/models/upload_task.dart`：上传任务子类（本地路径、目标目录、服务端相对路径）。
- `lib/data/shared_file_intake.dart`：Android 分享/打开文件后的 Dart 接收与上传入口。
- `lib/data/json_task_store.dart`：下载/上传共用的 JSON 任务存储与写入队列。
- `lib/pages/home_page.dart`：主页与任务页入口。
- `lib/pages/profile_page.dart`：我的页面空顶栏与设置入口。
- `lib/pages/settings_page.dart`：设置页与主题切换。
- `lib/theme/theme_controller.dart`：主题状态读取、切换和持久化。
- `lib/pages/transfer_page.dart`：下载/上传任务列表（复用通用组件）。
- `lib/widgets/transfer_task_list.dart`：通用任务列表壳、监听和空状态。
- `lib/widgets/transfer_task_tile.dart`：通用任务行布局、进度条和长按钩子。
- `lib/pages/main_shell.dart`：底部导航与顶层页面切换。
- `lib/pages/file_list_page.dart`：目录列表、文件下载、长按文件夹打包下载、上传入口。
- `android/app/src/main/kotlin/.../MainActivity.kt`：Android 分享/打开文件的接收、缓存和 MethodChannel。
- `lib/utils/filename.dart`：文件名与图标路径工具。
- `lib/utils/download_url.dart`：根据服务端返回的相对路径拼接文件下载直链。
- `lib/utils/icons.dart`：下载/上传共用的传输状态图标与逐帧动画。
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
