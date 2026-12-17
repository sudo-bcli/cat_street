# Cat Street

[English](README.md) · 简体中文 · [在 itch.io 上游玩](https://bcli.itch.io/cat-street)

一只猫咪邮递员从美国小镇出发，决定抄条近路，直接穿过地球。在这款横版冒险游戏里，你可以从街头一路飞越云层，进入地球轨道，也可以钻进地下洞穴，从地球另一面的亚洲倒立着冒出来。

![夕阳下的街头，猫咪邮递员在条纹遮阳棚之间向敌猫发射信封](docs/screenshots/street.png)

## 玩法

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

用 Godot 4.7.2 打开 [project.godot](project.godot)，按 F5 运行游戏。主场景是 [Delivery.tscn](Delivery.tscn)。

## 开发起源与鸣谢

bcli 最初用 Godot 3 花了十天时间制作原型，参加了 [Linux Game Jam 2022](https://itch.io/jam/linux-game-jam-2022)。可通过 [linux-game-jam-2022 标签](https://github.com/sudo-bcli/cat_street/tree/linux-game-jam-2022) 查看当时参赛的源码。

[音乐来源与署名](MUSIC.md) · [GNU GPL v3 许可证](LICENSE)
