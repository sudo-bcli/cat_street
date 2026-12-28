# Cat Street

[English](README.md) · 简体中文 · [在 itch.io 上游玩](https://bcli.itch.io/cat-street)

一只猫咪邮递员从美国小镇出发，决定抄条近路，直接穿过地球。在这款横版冒险游戏里，你可以从街头一路飞越云层，进入地球轨道，也可以钻进地下洞穴，从地球另一面的亚洲倒立着冒出来。

![夕阳下的街头，猫咪邮递员在条纹遮阳棚之间向敌猫发射信封](docs/screenshots/street.png)

## 玩法

在邮局按 **1、2、3** 选择穿越两层、三层或五层的订单。跟随箭头前往下一站，到达投递目标后把信投进红色邮箱。五层订单需要取件后折返。从宇宙出发时，先向右飞去取信。

击败 43 种猫咪可以集齐图鉴，完成挑战还能获得 10 枚邮票。暂停后可以重播猫咪攻击、调整音量、切换六种语言或导出本地存档。导入备份请回到主菜单。详见[投递指南](docs/PLAYTEST.md)。

发射信封或跳起来踩倒敌猫，就能为传送门充能。第一道门需要 12 点能量。通常每击败一只敌猫可得 1 点，站在平台上击败敌猫可得 2 点。充满后，跳进或飞进传送门即可前往相邻区域。错过传送门也会保留已攒下的能量。

| 动作 | 操作 |
| --- | --- |
| 左右移动 | A / D 或 ← / → |
| 跳跃、二段跳 | 按空格跳跃，在空中再按一次可二段跳 |
| 向下穿过平台 | S 或 ↓ |
| 飞行时升降 | W / S 或 ↑ / ↓ |
| 发射信封 | 按住 J 或 Z 连射，也可以按住鼠标左键瞄准射击 |
| 暂停或继续 | P 或 Esc |
| 开关音乐 | M |

## 从源码运行

用 Godot 4.8 打开 [project.godot](project.godot)，按 F5 运行游戏。主场景是 [game/Delivery.tscn](game/Delivery.tscn)。

从 [game/Delivery.gd](game/Delivery.gd) 的 `_physics_process` 看每帧的执行顺序，从 `begin_order` 看一趟投递如何开始。改动某个玩法时，可以直接从下表找到对应目录。

| 想修改的内容 | 位置 |
| --- | --- |
| 投递路线、取信与邮箱 | [game/orders](game/orders) |
| 地形、传送门、世界切换与视差背景 | [game/world](game/world) |
| 敌人波次、攻击行为、猫咪编号和动画 | [game/combat](game/combat)、[game/cats](game/cats) |
| 角色绘制、菜单和多语言文本 | [game/rendering](game/rendering)、[game/ui](game/ui) |
| 音量、切歌与存档 | [game/audio](game/audio)、[game/save](game/save) |
| 图片、录音、字体和授权文件 | [assets](assets)、[音乐署名](MUSIC.md) |

在项目根目录运行 `python tools/test.py`，会导入资源并运行 [tests](tests) 中的全部回归测试，包括 18 条路线。可用 `GODOT` 环境变量指定 Godot 4.8 的路径。

运行 `python tools/release.py --preview-web` 可测试当前工作区，并在本地[生成精简版 Web 压缩包](docs/PLAYTEST.md#packaging)。

## 开发起源与鸣谢

bcli 最初用 Godot 3 花了十天时间制作原型，参加了 [Linux Game Jam 2022](https://itch.io/jam/linux-game-jam-2022)。可通过 [linux-game-jam-2022 标签](https://github.com/sudo-bcli/cat_street/tree/linux-game-jam-2022) 查看当时参赛的源码。

[音乐来源与署名](MUSIC.md) · [GNU GPL v3 许可证](LICENSE)
