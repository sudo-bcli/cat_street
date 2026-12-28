# 猫猫街 v1.0.0 — 最后一次投递

[English](README.md) · 简体中文 · [在 itch.io 上游玩](https://bcli.itch.io/cat-street) · [官网与游玩指南](https://sudo-bcli.github.io/cat_street/) · [v1.0.0 发布说明](https://github.com/sudo-bcli/cat_street/releases/tag/v1.0.0)

在《猫猫街》（Cat Street）里，你是一只爱抄近路的猫咪邮递员。踩着美国小镇的遮阳棚来个二段跳，再穿过云层飞进宇宙。想去亚洲？直接穿过地心，从地球另一头倒立着钻出来！

选一张投递单，跟着箭头把信送到红邮箱。这一班，你能送出多少封信？

![夕阳下的街头，猫咪邮递员在条纹遮阳棚之间向敌猫发射信封](docs/screenshots/street.png)

在 itch.io 点击 **Run game**，就能用键盘在浏览器里游玩。也可以[下载 Windows、Linux 或 macOS 版 v1.0.0](https://bcli.itch.io/cat-street#download)。Mac 试验版支持 Intel 和 Apple 芯片，未经苹果公证，可能被系统拦截。

## 游玩指南

在标题画面按 **空格**，从三张投递单里选一张。游戏共有 **18 条路线**，串起街头、天空、宇宙、洞穴和亚洲五个世界。每个世界都有自己的风景、音乐和邮递员装扮。

| 投递单 | 穿越传送门的次数 | 路线 |
| --- | --- | --- |
| 1 · 简单 | 2 次 | 单程短途投递 |
| 2 · 困难 | 3 次 | 单程长途投递 |
| 3 · 挑战 | 5 次 | 在宇宙或亚洲取件后折返 |

1. **带着五颗心出发。** 从宇宙出发时，先向右飞，接住长翅膀的信封。击碎陨石还能额外充能。
2. **给传送门充能。** 躲开攻击，从上方踩猫，或发射信封。每击败一只猫获得 1 点能量，站在平台上击败则得 2 点。第一扇传送门需要 12 点。
3. **跟着箭头走。** 跳进或飞进充好能的传送门。错过了也没关系，能量会保留到下一扇门。每次穿越恢复一颗心，最多五颗。下一扇门所需能量增加 2 点，最高 18 点。
4. **把信送到红邮箱。** 按顺序经过所有站点后，在终点碰一下红邮箱就能送达。错过了邮箱，它还会再次出现。

送达后，在结算画面按 **Enter** 继续接单，保留得分和剩余生命。失败后按 **Enter** 会重试同一条路线，恢复五颗心，得分归零。按空格不会跳过结算画面。

## 猫咪、连击与邮票

- **43 只猫咪。** 路上会遇到不少网上的老熟人。击败一只猫就能把它收进「猫咪图鉴」，随时重播它的攻击动作和音效。
- **连击。** 连续击败猫咪可以提高得分倍率。5 连击加快射速，8 连击同时发射两封信，12 连击触发 5 秒的高速连发。受到伤害或连续 4 秒没有击败猫咪，连击就会中断。
- **10 枚邮票。** 打开「邮册」查看每枚邮票的解锁条件，完成挑战就能收集邮票。

## 操作说明

| 按键 | 操作 |
| --- | --- |
| `Space` | 开始游戏或确认菜单选项 |
| `1` / `2` / `3` | 接单（简单 / 困难 / 挑战） |
| `A` / `D` 或 `←` / `→` | 左右移动 |
| `Space` / `W` / `↑` / `Enter` | 跳跃，空中再按一次二段跳 |
| `S` / `↓` | 穿过平台下落 |
| `W` / `S` 或 `↑` / `↓` | 在天空和宇宙中升降 |
| `J` / `Z` | 按住连发信封 |
| 鼠标左键 | 按住并移动鼠标，瞄准射击 |
| `P` / `Esc` | 暂停或继续 |
| `M` | 开关音乐 |
| 方向键 / `WASD` / `Tab` | 切换菜单选项 |
| `Enter` | 确认选择，结算时继续接单或重试 |
| `Esc` | 返回上级菜单 |

## 语言与存档

在标题画面或暂停菜单可以调整音量，也可以打开「语言」，选择简体中文、英语、日语、韩语、俄语或西班牙语。

游戏纪录、猫咪图鉴和邮票会自动保存在设备或浏览器里。网页版和桌面版可以互转存档。在标题画面或暂停菜单选择「存档 → 导出备份」，再到另一个版本的标题画面选择「存档 → 导入存档」。清除浏览器数据前记得先导出备份。备份不包含正在进行的投递。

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

[投递与测试指南](docs/PLAYTEST.md)详细说明了路线判定、存档格式和逐项测试方法。

## 开发起源与鸣谢

[Linux Game Jam 2022](https://itch.io/jam/linux-game-jam-2022) 是 bcli 参加的第一场 Game Jam。bcli 用 Godot 3 花了十天做出《猫猫街》的原型。四年后，bcli 回来完成了这款游戏。itch.io 上标有 `2022_jam` 的下载是当年的原型，对应的源码保存在 [linux-game-jam-2022 标签](https://github.com/sudo-bcli/cat_street/tree/linux-game-jam-2022)。

亚洲场景的配乐《[Upbeat Chinese New Year](https://www.free-stock-music.com/alex-productions-upbeat-chinese-new-year.html)》由 [Alex-Productions](https://onsound.eu/) 创作，来自 Free Stock Music，采用 [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/deed.en_US) 许可。

[音乐来源与署名](MUSIC.md) · [GNU GPL v3 许可证](LICENSE)
