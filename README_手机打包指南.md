# PUBGM-Lite 里程碑 1（Godot 4.x 引擎版 + 手机云打包方案）

## 为什么不在手机本地直接导出 APK？
如规格书《附录 A》所述，Godot 导出 APK 仍需桌面版编辑器（或 headless Linux 容器）配合 Android SDK / JDK 与 `export_templates` 编译。
本工程已内置 **免密钥 GitHub Actions 云端自动打包配置（`.github/workflows/build-android.yml`）** 与 **`export_presets.cfg`**，你无需任何许可证密钥，在手机浏览器上传代码即可自动出包下载 APK。

## 手机端直接打包步骤
1. 在手机浏览器登录 GitHub，新建一个仓库（例如 `pubgm-lite-godot4`）。
2. 将本压缩包解压后的全部文件上传到仓库根目录（包含 `.github/workflows/build-android.yml`、`project.godot`、`export_presets.cfg`、`scripts/`、`scenes/`、`data/`）。
3. 打开仓库的 **Actions** 标签页，选择 **Build Godot 4 Android APK**，点击 **Run workflow**（或推送代码后自动触发）。
4. 等待约 3–5 分钟编译完成，在工作流页面的 **Artifacts** 区域直接点击下载 `PUBGM-Lite-Godot4-APK` 并安装到手机。

## 本里程碑已包含模块（严格对应 Godot 版规格书第 1–5、19、21、22 章）
- `project.godot`：锁定 `physics_ticks_per_second=50`、`max_fps=60`、`vsync_mode=0`、`Mobile` 渲染器、ASTC 压缩。
- `res://scripts/core/mesh_builder.gd`：基于 `SurfaceTool` 与 `ArrayMesh` 的全套程序化基元库（Box/Cylinder/Tube/Sphere/Torus/Loft/Extrude/Cone/Plane/Billboard/Decal + AddCut/Twist/NoiseDisplace + AutoCollider + 网格自检）。
- `res://scripts/config/game_config.gd` & `res://data/game_config.json`：全局数值自定义 `Resource` 与 JSON 热更导出。
- `res://scripts/core/quality_auto_scaler.gd`：启动 2 秒 `MultiMeshInstance3D` 基准测试、`OS`/`DisplayServer`/`RenderingServer` 机型无关自动分级、动态分辨率缩放（`scaling_3d_scale`）及 `S01` 运行时截图自检按钮。
- `res://scripts/core/object_pool.gd`：零 GC 对象池（`hide()`/`show()` 复用）。
- `res://scenes/main_scene.tscn` & `res://scenes/main_scene.gd`：开箱即跑的 S01 七类基元全家福与 60FPS 性能面板场景。
