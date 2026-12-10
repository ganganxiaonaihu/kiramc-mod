<div align="center">

# kiramc-mod · KiraAI Minecraft Bridge Mod

Connect KiraAI’s Minecraft connector plugin to your Minecraft client: **in-game chat ↔ KiraAI, hold-to-talk voice, command execution, and game state/event reporting**.

English | [简体中文](README.zh.md)

</div>

> 🧠 **Framework:** [KiraAI](https://github.com/xxynet/KiraAI) — install the framework and the [`naihu_minecraft` plugin](https://github.com/ganganxiaonaihu/-) first.
>
> This repository only ships the Minecraft-side mod.

## Download

| Minecraft | Loader | File |
| --- | --- | --- |
| 1.20.1 | Forge 47.x | [`jars/kiramc-forge-1.20.1-1.8.0.jar`](jars/kiramc-forge-1.20.1-1.8.0.jar) |
| 1.21.1 | NeoForge 21.1.x | [`jars/kiramc-neoforge-1.21.1-1.5.0.jar`](jars/kiramc-neoforge-1.21.1-1.5.0.jar) |

The same jars are attached to every GitHub **Release**.

## Features

- Type `#` + message in the chat box to talk to her privately (intercepted, not sent to the server)
- Normal chat is forwarded to her as well (can be disabled in the plugin)
- Hold `V` to talk; release to send — recognized by the plugin’s global default STT
- Her replies appear in the chat bar and (when enabled) are spoken with the global default TTS
- She can run vanilla commands for you via packets, without using the chat input box
- State is reported every 5 s: health, food, dimension, coordinates, weather, held item, look target, movement state, armor, XP…
- Game events (village, diamond, creeper, low HP, night, advancement, rain, lava, pets, hunger…) are reported to the plugin, which decides whether to speak up
- **Automatic microphone selection** — Windows defaults are often silent virtual devices

## Install

1. Install and enable the [KiraAI](https://github.com/xxynet/KiraAI) framework and the [`naihu_minecraft`](https://github.com/ganganxiaonaihu/-) plugin.
2. Download the jar matching your loader and put it into the instance’s `mods/` folder.
3. Launch the game; `[Kira] Connected to KiraAI` should appear in chat.
4. Enter a world, then press `V` to talk or type `#hello`.

## Config (`config/kiramc.json`)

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

- `voice_device`: empty = auto-pick the device with actual sound; or a substring such as `Realtek`.
- `relay_system_chat`: forward system messages (deaths, advancements…) to the plugin as context events (does not trigger replies).

## Commands

| Command | Purpose |
| --- | --- |
| `#message` | Talk to her only; not sent to the server |
| `/kira status` | Show bridge status |
| `/kira reconnect` | Reconnect manually |
| `/kira mic` | Show the current microphone device |
| `/kira voice` | Start/stop recording manually |

## Build from source (Windows)

Requirements: the target MC version already installed once (so `.minecraft/libraries` exists), plus:

- Forge 1.20.1: JDK 17
- NeoForge 1.21.1: JDK 21 (the script defaults to `D:\工具\Java21\...`; edit `$javaHome`)

```powershell
# Forge 1.20.1
.\build.ps1 -McVersion 1.20.1

# NeoForge 1.21.1
.\build_neoforge.ps1
```

Outputs go to `dist/`. The classpath is discovered automatically from `.minecraft\libraries`.

## Troubleshooting

- No speech recognition: check the game log for `[kiramc] 录音开始 … 设备=…` and make sure it is not a silent virtual device; `/kira mic` shows the current device.
- Not connecting: confirm KiraAI is running, the plugin is enabled, and port `18765` is free.
- No state updates: the mod only reports while you are in a world.

## License

MIT.
