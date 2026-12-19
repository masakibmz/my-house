# 晴川造景盒 · 素材替换

两个目录都可以留空。把 PNG 放在工程内，完全退出游戏后重新打开 `Play.cmd`。运行时直接读取磁盘上的文件，无需打开 Godot 编辑器重新导入。移走图片再启动会恢复内置版本。道具先读取自定义 PNG，再尝试 models 下的 Blender 网格，缺失时回退到代码建模。表面材质先读取 textures 下的自定义图，再读取 patina 下的内置贴图。正在运行时不会反复扫描磁盘。

## 表面纹理

| 文件 | 对应部件 |
| --- | --- |
| `textures/roof_tile.png` | 筒瓦、脊瓦与瓦面 |
| `textures/stone_wall.png` | 堤岸、青石台阶、基座与部分陶盆 |
| `textures/plaster.png` | 灰泥与拱廊 |
| `textures/wood_plank.png` | 木墙、梁柱、窗框、木制招牌 |
| `textures/paving.png` | 步道铺石 |
| `textures/metal.png`、`textures/paint.png` | 金属与漆面 |
| `textures/leaf.png`、`textures/cloth.png` | 花叶和织物 |

同名文件加 `_normal` 会替换切线空间法线图，例如 `textures/roof_tile_normal.png`。使用 RGB、OpenGL 方向的法线图。两种贴图可独立提供，缺失的通道会用程序噪声补全。其余可用材质 ID 为 `glass`、`bulb`、`lantern`、`paper`、`room`、`neon`，默认是玻璃或自发光表面。

建议用 1024 或 2048 像素的方形无缝纹理，避免画入定向阴影。材质颜色会与 C 键选定的色板相乘，使用浅色中性底图更容易控制色调。程序化纹理使用 512 像素噪声、法线和独立粗糙度，按世界坐标三向投射。

## 高清细节件

`props/<piece_id>.png` 会把该模型替换为投影可见、透明边缘抗锯齿的双面立牌。仍保留摆放、镜像、选取、撤销和周期运动。图片本身不包含原模型的内部灯具、玻璃、立体轮廓或分色结构，切换色板不会给整张照片强制染色。

| 示例文件 | 替换目标 | 建议画布宽高比 |
| --- | --- | --- |
| `props/sakura.png` | 樱花树 | 103∶103 |
| `props/sign_cafe.png` 或 `props/cafe.png` | 茶屋横匾 | 48∶13 |
| `props/cat.png` | 橘猫 | 18∶11 |
| `props/hydrangea.png` 或 `props/bush.png` | 绣球花 | 32∶17 |
| `props/train.png` | 单节车厢 | 117∶44 |

其他 ID 和宽高比见 `scripts/data/catalog.gd` 的 GROUPS，每行前四项为 ID、名称、宽、高。直接 ID 优先于别名。透明 PNG 建议在长边使用 1024 像素或以上，主体底部居中并靠近画布下缘。程序按积木原始宽高铺满图片，点击透明空白会穿过。不要将图片另存为 JPG 后只改扩展名。

存档只记录 ID 和姿态，替换图片后打开旧作品也能使用新素材。分享源码时一并带上两个目录和有权分发的 PNG。若另行打包为 PCK，需要保留运行时可读取的原始 PNG 或相应改用资源导入管线。
