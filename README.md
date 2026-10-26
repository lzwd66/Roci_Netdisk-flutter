# net_disk

Flutter 实现的局域网文件共享 Android 客户端。目标功能：目录浏览、文件上传、文件下载、文件夹打包下载。

## 当前状态

- 目录浏览界面已完成，当前使用临时模拟数据。
- 服务器地址设置、真实目录接口、文件上传、下载、文件夹打包下载尚未接入。
- 后端可直接对接的稳定端点：`GET /download/<path>`、`GET /download_folder/<path>`。
- `GET /api/list`、`POST /api/upload` 待最终 API 文档确认后再实现。
- `docs/api-v2.md` 是接口草案，不是最终契约。
- 资源目录 `assets/` 由项目所有者自行维护，不属于当前开发路线。

## 代码结构

- `lib/main.dart`：应用入口。
- `lib/app.dart`：全局主题与首页。
- `lib/models/file.dart`：目录条目模型。
- `lib/data/file_repository.dart`：目录数据访问，当前为模拟实现。
- `lib/pages/file_list_page.dart`：目录列表页。
- `lib/utils/filename.dart`：文件名与图标路径工具。
- `test/widget_test.dart`：目录列表页的 Widget 测试。

## 运行

```bash
flutter pub get
flutter run
```

Android 模拟器访问宿主机服务使用 `10.0.2.2`；真机使用电脑的局域网 IP。

## 文档

- `docs/api-v2.md`：接口草案（非最终稿）。
- `docs/roadmap.md`：阶段与 Commit 规划。
