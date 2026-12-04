# Far Far West — 游戏内修改器（0.5.0）

[English](README.md) · 在 Nexus 页面的 Files 标签下载 0.5.0 · [完整安装指南](INSTALL.zh-CN.md)

本版本在 Tranquilly0122 原修改器（Nexus mod 116）基础上适配游戏 0.4.0.0，沿用其 MIT 许可。

玩家优先安装 [Nexus 游戏专用框架（mod 2）](https://www.nexusmods.com/farfarwest/mods/2?tab=files)。选择 UE4SS-FarFarWest 3.0.1.1183 Frostburn 玩家主文件（文件 242）。游戏 0.4.0.0（12 月 3 日更新）还需要 [UE4SS 热修复（Nexus mod 133）](https://www.nexusmods.com/farfarwest/mods/133)：按其说明复制签名文件，并设置 `HookProcessInternal = 0`。本内容包不覆盖框架文件。[UE4SS GitHub](https://github.com/UE4SS-RE/RE-UE4SS)保留为上游来源。

F2 打开修改器，F4 中英搜索奇术卡。永久进度在酒馆修改：选中项目、输入目标总量数字、按应用/F1 一次，阅读提示并在正常保存、重新加载后确认保留。完整指南覆盖具体目录、首次安装、旧版迁移、启用、键位、应用保存和回滚。

安装或修改进度前，完整退出游戏，通过资源管理器备份 `%LOCALAPPDATA%\FarFarWest\Saved\SaveGames`，并单独保留 Mod 的 Data 备份。完整指南补充了同值应用检查，以及启动崩溃、无法修改数据的分步排查。

功能包括金币、灵魂、蓝图、任务代币、票券、鱼币与圣诞铃铛，角色/武器/魔法流派等级，188 张奇术卡（含游戏 0.4.0.0 幸运类奇术卡）；设置中选择地面或直接获得奇术卡，任务内按 F3 执行。

目标框读取失败时会取消应用并显示原因。应用失败会标明出错阶段，可按安装指南排查。修改永久进度前，需要在酒馆等自己的角色和存档加载完成。

原创代码和文档采用 [MIT](LICENSE)，游戏资料与依赖遵循[第三方声明](THIRD-PARTY-NOTICES.md)。

2026-11-04 三个 Mod 的源码审计通过 120 份原生 Lua 测试及两项 Wasmoon 夹具测试。本独立候选包通过 46/46 份原生 Lua 测试及 48/48 份 Wasmoon 测试（含两项夹具测试）。本独立包补充应用选择、预览缓存、等级 1 所有权、设置恢复与打包映射回归。测试中的原生 UObject 和保存边界由模拟实现；本次发布没有新增实机游戏、帧率或磁盘耐久性验收。
