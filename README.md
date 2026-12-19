# 晴川造景盒 · Harukawa Diorama

用 53 种实体微缩零件和 6 位可解锁居民搭一条海边商店街。沿着堤岸散步，等电车经过，或把喜欢的街景拍成一张壁纸。场景、角色、纹理和音效均可由代码生成。也可以[放入自己的高清贴图和透明道具](assets/README.md)。

![海风商店街](artifacts/preview/02-dusk.png)

## 启动

- 本机 Windows 桌面版直接双击 `Play.cmd`，双击 `Editor.cmd` 打开工程。首次启动可能需要等待显卡编译着色器。
- 从源码运行时使用 **Godot 4.5.1 标准版 + Forward+**。导入根目录的 `project.godot`，按 F5。也可以在根目录运行 `godot --path .`。
- Windows 启动脚本优先使用本机的 `.local/godot.exe`，其次查找 PATH。引擎和 FFmpeg 属于本机工具，未纳入 Git。中文界面使用系统字体，推荐微软雅黑或思源黑体。

## 先玩一分钟

进入后是可拆改的「海风商店街」。从左栏选一件零件，移到镇上，左键盖章。点顶部「存档 → 新建空白街景」可以从零开始。「演示街景」、清空、读取和普通编辑均可撤销。退出前记得主动保存。

| 操作 | 效果 |
| --- | --- |
| A / D、左右方向键、中键或右键拖动 | 横向漫游 |
| 左键、右键点按 | 放置、按模型的几何范围删除最靠前的零件 |
| 滚轮、W / S、底部数字 | 在 7 层之间移动预览，1 为远景，7 为前景 |
| C、底部色点 | 切换配色，支持的模型有四种方案 |
| M | 开关移动工具。按住左键拖动，滚轮换层，F 镜像，C 换色。释放后也能继续编辑选中的模型。Esc 取消拖动并退出 |
| 中键点按、Alt + 左键 | 吸取现有零件的类型、颜色、层级与镜像。中键拖动仍可漫游 |
| 左键横拖 | 护栏、绣球、石墙、盆栽、垂藤可以连铺。一次撤销回退整笔 |
| Shift | 暂停网格和边缘吸附 |
| F、R | 水平翻转、同类随机 |
| Ctrl + Z、Ctrl + Y | 撤销、重做 |
| Ctrl + S | 打开五个作品槽位 |
| 电车 | 开关整条铁道。也可在「动态」里重新放置轨道，用 F 改变行车方向 |
| 回放 | 约 5 秒内按放置顺序重现当前作品 |
| Tab、Esc | 切换纯享全屏、返回 |

试着把两台空调外机并排放。发现的居民会永久加入「动态」分类。可点标题栏中的问号查看帮助。

## 壁纸取景器

1. 按右上角「取景」，选择横屏桌面或竖屏手机。按住左键拖动街景，滚轮缩放画框。相机沿水平方向移动，画框中心固定。
2. 点击晴朗午后、橘子黄昏、蓝调雨夜或樱吹雪。静态 PNG 会保留当前动画相位。视频从统一周期的起点开始。
3. 选择 30 或 60 fps，点击「导出动态壁纸」。等待 360 或 720 张无界面画面写入后编码。绘制阶段按 Esc 可取消。请给临时 PNG 预留数 GB 空间。
4. 成功后会打开输出目录。导出文件为 H.264、yuv420p、CRF 16、无音轨的 12 秒 MP4，尺寸为 1920 × 1080 或 1080 × 1920。播放器需开启循环。

引擎按顺序检查 `FFMPEG`、`FFMPEG_PATH`（均为可执行文件路径）、PATH、工程的 `.local/`、程序同目录与常见安装位置。需要带 libx264 的 FFmpeg。缺少编码器或编码失败时，完整 PNG 序列和 `merge.txt` 会留在导出目录。可用界面按钮复制命令，装好 FFmpeg 后直接运行。

| 文件 | 位置 |
| --- | --- |
| 本地作品 | `user://saves/street_1.json` 到 `street_5.json` |
| 已发现居民 | `user://saves/residents.json` |
| 高清壁纸 | `user://wallpapers/` |
| Windows 上的 user:// | `%APPDATA%\Godot\app_userdata\Harukawa Diorama\` |
| 实机截图 | [晴朗午后](artifacts/preview/01-afternoon.png) · [橘子黄昏](artifacts/preview/02-dusk.png) · [蓝调雨夜](artifacts/preview/03-rain-night.png) |

## Blender 模型

工程带有 21 件 GLB 和 5 张表面贴图，正常游玩无需 Blender。用 Blender 5.3.1 打开 `artifacts/atelier/Harukawa-Atelier.blend` 查看可编辑网格。游戏使用 `scripts/art/workshop.gd` 读取 `assets/models/` 并应用配色与照明。

在 Windows 上用 `tools/blender/Rebuild.cmd ivy` 重建指定模型，省略名称会重建所有模型与贴图，并覆盖对应文件。默认引擎位置为 `E:\blender\blender.exe`，可通过环境变量 BLENDER 指定。手动修改过 GLB 请先备份。生成脚本位于 `tools/blender/`。

## 开发与验收

`main.tscn` 和 `scripts/main.gd` 组装世界与输入。积木目录和组合规则位于 `scripts/data/catalog.gd`，演示街道位于 `scripts/data/demo.gd`。实体建模工厂位于 `scripts/art/mesh_kit.gd`，建筑、屋顶、街道、植物、居民和电车分别使用 `mesh_*.gd`。PBR 与替换素材由 `scripts/art/materials.gd` 加载。建造历史与存档位于 `scripts/world/builder.gd`，实例、阴影和周期动作位于 `pieces.gd`，海岸背景位于 `coast.gd`。天气、反馈、取景导出分别位于 `scripts/systems/`。界面位于 `scripts/ui/hud.gd`。

独立 SubViewport 和相机共享 3D 世界，工具栏在主窗口 CanvasLayer。取景相机用垂直半视角正切与画框相对高度换算 FOV。所有周期性变化从统一时钟读取相位，采样时间为 `i / fps`，区间为 `[0, 12)`。不追加重复尾帧，避免停顿。水面使用屏幕空间反射，镜头外的建筑不会出现在倒影里。

执行以下命令之一即可自检。第一条使用真实显卡并输出截图。第二条只检查逻辑，适用于无图形设备的环境。检查会使用独立的临时槽位，结束后清除。

```powershell
.\.local\godot.exe --path . --resolution 1920x1080 --audio-driver Dummy --script res://tests/smoke.gd -- --smoke
.\.local\godot.exe --headless --path . --script res://tests/smoke.gd -- --smoke
```

V0.1 的积木 ID、放置顺序、七层编号和五个存档文件名保持可用。格式 2 新增 swatch、turn、stretch，缺失时默认第一个配色、零偏转、高度倍率 1。载入不会自动改写原文件。由于积木有了厚度，原有造景中的紧贴部件可能需要用 M 稍作调整。

通过后日志会出现 `SMOKE COMPLETE  failures=0`。图形检查也会验证取景投影、0 秒与 12 秒原始像素完全一致，以及中间帧确有变化。
