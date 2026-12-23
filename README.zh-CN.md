# UNIX Style WM — Solaris / IBM AIX CDE 风格 FVWM3 配置

[English](README.md) | [简体中文](README.zh-CN.md)

一套还原 1990 年代 **Sun Solaris / IBM AIX CDE (Common Desktop Environment)** Motif 工作站观感的 **FVWM3** 桌面配置，运行于 X11（当前用于 NixOS，支持 LightDM 与 `startx`）。

## 主要特性

- **经典 Motif / CDE 窗口装饰**：3D 凸起斜角边框与标题栏（`BorderWidth 6`、`HandleWidth 6`、`TitleStyle Height 24`）、Motif 风格三键标题栏（菜单横杠、最小化小方块、最大化大方块）以及 MWM 风格菜单。
- **多显示器 CDE 前面板（Front Panel）**：基于 `FvwmButtons` 的模板（`frontpanel.fvwm`），由 `scripts/sync-panels.sh` 按每个活动 RandR 显示器自动生成并居中置底，同时动态设置各屏 `EwmhBaseStruts`（底部保留 `92px`）。
  - 左右纹理抓手
  - 模拟时钟（`urclock`）、日历块（`FvwmScript-CDECalendar`）及实时状态条（`FvwmScript-CDEStatus`：CPU / MEM / BAT / VOL）
  - 带向上展开子面板抽屉的启动器（`Term`、`Files`、`Web`、`Style`、`Tools`）
  - 中央 2×2 工作区切换区（`One · Main`、`Two · Dev`、`Three · Web`、`Four · Sys`），集成锁屏、退出、Pager 开关和窗口列表按钮
- **双屏与 NVIDIA Reverse PRIME**：`scripts/setup-displays.sh` 在需要时自动将 `NVIDIA-G0` 关联到 `modesetting`，并在检测到 `HDMI-1-0` 连接时以 `1920x1080@60` 扩展在 `eDP-1` 右侧。
- **实时配色切换**：在 **Style Manager** 菜单中切换 4 套 CDE 配色方案。`scripts/set-palette.sh` 会持久化当前主题并同步 FVWM3、Fcitx5、Dunst（`dunstrc`）、`stalonetray`（`stalonetrayrc`）、GTK2/GTK3（`CDE-Workstation`）和 XFile（`xfile-colors.xrdb`）：
  - `solaris-cde`（绛红 / 青绿）
  - `aix-workstation`（钢蓝 / 石灰）
  - `solaris-terracotta`（陶土红 / 沙色）
  - `motif-graphite`（深石板 / 石墨灰）
- **背景图案与壁纸**：支持平铺 XBM 背景（`weave`、`paver`、`lattice`、`circuit`、`stipple`、`solid`）与 `feh` 壁纸（`ibm-aix-stripes.jpg`、`solaris-teal-geometric.jpg`、`unix-cad-topography.jpg`），并可按工作区独立设置背景。
- **配套桌面组件**：
  - `picom`（`xrender`、`vsync`、零圆角、无阴影与淡入淡出）
  - `dunst`（随配色同步、右上角弹出、零圆角通知）
  - `stalonetray`（固定于主屏 `FvwmPager` 下方、可随时开关）
  - `XFile` Motif 文件管理器启动脚本（`scripts/launch-xfile.sh`，优先使用系统 `xfile`，依次回退到 `~/repos/xfile/result/bin/xfile` 和 `pcmanfm`）
  - `dotfiles-backup/Xresources`：`Xft.dpi: 120`、`IBM Plex Mono` + `Noto Sans Mono CJK SC`、复古 P31 磷光屏终端配色
  - LightDM / `startx` 共用会话初始化（`dotfiles-backup/xprofile` 与 `dotfiles-backup/xinitrc`），自动启动 `fcitx5`、`xss-lock`、Polkit 代理、`blueman-applet`、`qtalarm` 和低电量提醒脚本（`scripts/battery-watch.sh`）。

## 目录结构

```text
~/.fvwm/
├── config                  # FVWM3 主配置（工作区、窗口样式、菜单、快捷键）
├── frontpanel.fvwm         # CDE 前面板（FvwmButtons）模板
├── picom.conf              # 合成器配置（Motif 风格零圆角 / 无淡入淡出）
├── dunstrc                 # 通知配置（由 set-palette.sh 自动同步）
├── stalonetrayrc           # 系统托盘配置（由 set-palette.sh 自动同步）
├── xfile-colors.xrdb       # XFile Motif 配色（由 set-palette.sh 自动同步）
├── palettes/               # 可切换的 CDE 配色方案（*.fvwm）
├── backdrops/              # 经典 XBM 平铺背景图案（*.xbm）
├── wallpapers/             # 工作站壁纸（*.jpg）
├── icons/                  # 面板、抓手及应用 XPM 图标
├── dotfiles-backup/        # ~/.xinitrc、~/.xprofile、~/.Xresources 快照
└── scripts/
    ├── FvwmScript-CDECalendar
    ├── FvwmScript-CDESession
    ├── FvwmScript-CDEStatus
    ├── backup-dotfiles.sh  # 同步 dotfiles 快照并在 ~/.fvwm 提交
    ├── battery-watch.sh    # 电池低电量 / 危急电量通知
    ├── cde-dmenu.sh        # 与当前配色同步的 dmenu_run 启动器
    ├── launch-clock.sh     # 随配色启动的 urclock 封装
    ├── launch-xfile.sh     # 带回退逻辑的 XFile 启动脚本
    ├── lock-screen.sh      # i3lock / slock / xlock 锁屏封装（使用当前配色）
    ├── media-ctl.sh        # pamixer / brightnessctl 控制 + Dunst OSD 反馈
    ├── menu-wallpapers.sh  # 动态生成壁纸菜单
    ├── screenshot.sh       # maim + xclip 截图脚本
    ├── set-backdrop.sh     # XBM 背景图案与 feh 壁纸管理
    ├── set-palette.sh      # 实时配色切换与跨工具同步
    ├── setup-displays.sh   # xrandr 与 NVIDIA Reverse PRIME 显示器配置
    ├── sync-panels.sh      # 多显示器前面板与 struts 同步脚本
    ├── sysinfo.sh          # FvwmScript-CDEStatus 遥测采集脚本
    └── toggle-tray.sh      # 开关 stalonetray 系统托盘
```

运行时状态文件（`.BGdefault`、`background.mode`、`background.ws.*.mode`、`per-workspace-bg.enabled`、`palettes/current.fvwm`、`backdrops/current.xbm`）已通过 `.gitignore` 忽略。

## 依赖组件

- **核心**：`fvwm3`、`xrandr`、`xrdb`、`picom`、`dunst`、`libnotify`（`notify-send`）、`stalonetray`、`dmenu`、`feh`、`urclock`
- **常用应用**：`urxvt`（可选 `xterm`、`alacritty`）、`firefox`、`xfile`（或 `pcmanfm`）、`fcitx5`、`qtalarm`、`blueman`、`pavucontrol`、`arandr`、`htop`
- **实用工具**：`i3lock`（或 `slock` / `xlock`）、`xss-lock`、`pamixer`、`brightnessctl`、`maim`、`xclip`
- **字体**：`TeX Gyre Heros`、`IBM Plex Mono`、`Noto Sans Mono CJK SC`、`Terminus`

## 安装与使用

1. 将本仓库克隆到 `~/.fvwm`：
   ```sh
   git clone git@github.com:nihil-sum/UNIX_style_wm.git ~/.fvwm
   ```
2. 从 `dotfiles-backup/` 复制会话配置文件到主目录（建议先根据本机情况检查 `~/.xprofile` 和 `scripts/setup-displays.sh` 中的显示器输出名等设置）：
   ```sh
   cp ~/.fvwm/dotfiles-backup/xinitrc ~/.xinitrc
   cp ~/.fvwm/dotfiles-backup/xprofile ~/.xprofile
   cp ~/.fvwm/dotfiles-backup/Xresources ~/.Xresources
   chmod +x ~/.xinitrc ~/.xprofile
   ```
3. 初始化一套配色（会生成 `palettes/current.fvwm` 并同步相关工具配置）：
   ```sh
   ~/.fvwm/scripts/set-palette.sh solaris-terracotta
   ```
4. 通过显示管理器（如 LightDM）选择 **FVWM3** 登录，或执行 `startx`。

### 备份与提交更改

使用 `backup-dotfiles.sh` 将 `~/.xinitrc`、`~/.xprofile` 和 `~/.Xresources` 同步到 `dotfiles-backup/` 并提交 `~/.fvwm` 中的所有变更：

```sh
~/.fvwm/scripts/backup-dotfiles.sh "说明本次改动"
git -C ~/.fvwm push
```

## 快捷键（`Alt` = `M`）

### 键盘

| 快捷键 | 功能 |
| :--- | :--- |
| `Alt + Return` | 打开终端（`urxvt`） |
| `Alt + d` | 命令启动器（`dmenu`） |
| `Alt + b` | 打开浏览器（`firefox`） |
| `Alt + q` | 关闭当前窗口 |
| `Alt + Shift + q` | 打开会话与电源对话框 |
| `Alt + f` | 切换最大化 |
| `Alt + Shift + f` | 切换全屏 |
| `Alt + i` | 图标化（最小化） |
| `Alt + s` | 折叠 / 展开窗口（Shade） |
| `Alt + Tab` | 窗口列表 |
| `Alt + Left / Right / Up / Down` | 窗口贴靠至左 / 右 / 上 / 下半屏 |
| `Alt + 1..4` | 切换到工作区 `One`..`Four` |
| `Alt + Shift + 1..4` | 将当前窗口移动到工作区 `One`..`Four` |
| `Alt + p` | 开关 `FvwmPager` |
| `Alt + t` | 开关 `stalonetray` 系统托盘 |
| `Alt + a` | 切换 `QTalarm` |
| `Alt + Shift + l` | 锁屏 |
| `XF86AudioRaiseVolume / LowerVolume / Mute` | 音量调节 / 静音（带 Dunst OSD） |
| `XF86MonBrightnessUp / Down` | 亮度调节（带 Dunst OSD） |
| `Print` / `Shift + Print` | 全屏 / 区域截图（保存至 `~/Pictures/Screenshots/` 并复制到剪贴板） |

### 鼠标

- **桌面背景**：左键 / 右键打开主菜单；中键打开窗口列表。
- **标题栏按钮**：左侧横杠（`1`）单击打开窗口菜单，双击或中键关闭；右侧内方框（`4`）最小化；右侧外方框（`2`）最大化。
- **标题栏**：拖动移动并置顶，双击最大化，中键折叠，右键打开窗口菜单。
- **窗口区域**：`Alt + 左键拖动` 移动窗口；`Alt + 右键拖动` 调整窗口大小。
