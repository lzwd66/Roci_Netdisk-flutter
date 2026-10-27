# net_disk

Flutter 实现的局域网文件共享 Android 客户端。目标功能：目录浏览、文件上传、文件下载、文件夹打包下载。

## 当前状态

- 目录浏览已接入真实 `GET /api/list`（当前接口草案）。
- 固定服务器地址 `http://172.23.229.126:5000` 与 dio 客户端已配置；文件上传、下载、文件夹打包下载尚未接入。
- 主页提供任务页入口；任务页暂时显示下载/上传两个 tab 的空状态。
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
- `lib/pages/home_page.dart`：主页与任务页入口。
- `lib/pages/transfer_page.dart`：上传/下载任务页，两个 tab 的空状态。
- `lib/pages/main_shell.dart`：底部导航与顶层页面切换。
- `lib/pages/file_list_page.dart`：目录列表页。
- `lib/utils/filename.dart`：文件名与图标路径工具。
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
