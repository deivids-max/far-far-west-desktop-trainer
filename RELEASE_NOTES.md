# FFWTrainer 0.4.0-beta.7

- Cancel delayed Apply when the selected progress entry or input context changes. Repeated entry loads reuse the active trainer; stopping cancels its native loop.
- Setting an absent or zero-XP item to level 1 now grants ownership while preserving existing partial XP.
- Recover readable settings in primary, rollback, then backup order. Failed writes retain the only complete backup.
- Reuse unchanged Joker previews and invalidate them after refresh, language, selection, search or mode changes.
- Keep the Trainer-specific canvas/input modules and standalone runtime dependencies in the package.

Install the runtime ZIP by copying the contents of GameRoot into the Far Far West Steam game folder. Use the Nexus mod 2 player framework, UE4SS 3.0.1.1183 Frostburn, file 242. Framework DLLs, settings and signatures are supplied by that dependency. The source ZIP is a separate developer download.

Validation: the three-mod source audit passed 120 native Lua test files and two Wasmoon fixture tests. The standalone candidate passed 46/46 native Lua files and 48/48 Wasmoon test files, including both fixture tests. Native UObject/save calls are simulated; no new live gameplay, FPS or native disk-durability result is claimed.

应用会在所选进度或输入上下文改变后取消；重复载入复用现有实例，停止时取消循环。等级 1 可正确获得未拥有的条目；设置按主文件、回滚文件、备份顺序恢复，失败写入保留完整备份。奇术卡预览缓存会在相关状态变化时更新。运行包与源码包分开提供，按安装指南复制 GameRoot 内容安装。
