<div align="center">

[English](README.md) | 简体中文

</div>

# kiramc-mod · KiraAI 我的世界桥接模组

> 🧠 **运行框架：**[KiraAI](https://github.com/xxynet/KiraAI) —— 本模组配合 KiraAI 的 naihu_minecraft 插件使用；先装框架与插件，再装本模组。


把 KiraAI 的「我的世界连接器」插件接进 Minecraft 客户端的配套模组：
**游戏聊天 ↔ KiraAI、按住 V 说话、代你执行指令、把游戏状态/事件告诉她**。

> 插件本体（Python 侧）在另一个仓库：**[naihu_minecraft 插件](https://github.com/ganganxiaonaihu/-)**
> 使用顺序：先装插件并启用 → 再按下面的版本表把对应模组放进 `mods/`。

## 下载

| 游戏版本 | 加载器 | 下载 |
| --- | --- | --- |
| 1.20.1 | Forge 47.x | [`jars/kiramc-forge-1.20.1-1.8.0.jar`](jars/kiramc-forge-1.20.1-1.8.0.jar) |
| 1.21.1 | NeoForge 21.1.x | [`jars/kiramc-neoforge-1.21.1-1.5.0.jar`](jars/kiramc-neoforge-1.21.1-1.5.0.jar) |

也可以在 **Releases** 页下载同样的 jar。

## 功能

- 聊天框打 `#` + 一句话直接找她（消息被拦截，不发到服务器）
- 正常聊天也会被转发给她（可在插件配置里关掉）
- 按住 `V` 说话，松开发送 → 插件用全局默认 STT 识别
- 她的回复显示在聊天栏；插件开启 TTS 时同时朗读
- 她能代你执行原版指令（走数据包，不占用聊天输入框）
- 每 5 秒上报状态：生命/饱食/维度/坐标/天气/手持物品/准星方块/移动状态…
- 游戏事件（村庄、钻石、苦力怕、低血、天黑、成就、下雨、岩浆…）上报给插件，
  由插件决定是否主动开口
- **自动挑选有声音的麦克风**（Windows 默认输入设备常常是静音虚拟声卡）

## 安装

1. 先装好并启用 KiraAI 插件 **[naihu_minecraft](https://github.com/ganganxiaonaihu/-)**。
2. 按版本表下载 jar，放进对应实例的 `mods/` 目录：
   - Forge 1.20.1：`kiramc-forge-1.20.1-1.8.0.jar`
   - NeoForge 1.21.1：`kiramc-neoforge-1.21.1-1.5.0.jar`
3. 启动游戏，聊天栏出现 `[Kira] 已连接 KiraAI` 即成功。
4. 进世界后按 `V` 说一句话；或打 `#你在干嘛`。

## 配置（`config/kiramc.json`）

```json
{
  "host": "127.0.0.1",
  "port": 18765,
  "bot_name": "Kira",
  "relay_system_chat": true,
  "voice_enabled": true,
  "voice_device": "",
  "trigger_prefix": "#",
  "commands_enabled": true,
  "command_max_per_minute": 6
}
```

- `voice_device`：留空 = 自动挑有声音的设备；也可以填设备名的一部分（如 `Realtek`）。
- `relay_system_chat`：把死亡/成就等系统消息作为“现场事件”转给插件（不触发回复）。

## 常用命令

| 指令 | 作用 |
| --- | --- |
| `#要说的话` | 只跟她说，不进服务器聊天 |
| `/kira status` | 查看桥接状态 |
| `/kira reconnect` | 手动重连 |
| `/kira mic` | 查看当前录音设备 |
| `/kira voice` | 手动开始/结束录音 |

## 从源码构建（Windows）

需要本机已安装对应 MC 版本（首次启动让启动器下载好 `libraries`），以及 JDK：

- Forge 1.20.1：JDK 17
- NeoForge 1.21.1：JDK 21（脚本默认用 `D:\工具\Java21\...`，可改 `$javaHome`）

```powershell
# Forge 1.20.1
.\build.ps1 -McVersion 1.20.1

# NeoForge 1.21.1
.\build_neoforge.ps1
```

产物在 `dist/`。构建脚本会自动从 `.minecraft\libraries` 发现 classpath。

## 排查

- 听不到识别 → 先看游戏日志 `[kiramc] 录音开始 … 设备=…`，确认不是静音虚拟设备；
  `/kira mic` 可看当前设备。
- 连不上 → 确认 KiraAI 在运行、插件已启用、端口 `18765` 未被占用。
- 状态不上报 → 必须进入世界（主菜单不采集）。

## 许可

MIT。