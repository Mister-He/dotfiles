# Asaki14/dotfiles 这套配置做了什么？ {#overview}

这是一套 macOS 桌面、终端和 AI 代理的个人配置。克隆后跑一次 `install.sh`，就能装好平铺窗口、统一主题、状态栏和一批终端工具。

- 桌面基于 omacosy 改造，负责窗口管理、状态栏和主题。
- `theme-set` 同时更换壁纸、状态栏和各应用的配色。
- 终端覆盖编辑、文件、任务、音乐和系统监控。
- 机器相关的值放在 gitignored 的 `*.local.*` 文件里。

@answer scope="macOS 26 Tahoe · main 分支 · 31 次提交"
@meta locale=zh-CN
@source readme title="dotfiles README" url=https://github.com/Asaki14/dotfiles/blob/main/README.md
@source installs title="install.sh" url=https://github.com/Asaki14/dotfiles/blob/main/install.sh
@source agents title="AGENTS.md" url=https://github.com/Asaki14/dotfiles/blob/main/AGENTS.md

## 安装一次会做哪几件事？ {#install}

`install.sh` 把配置链接进 `~/.config`，按 `Brewfile` 装包，写本机值，最后交给 omacosy 的安装器。

@workflow id=install-flow title="install.sh 的执行顺序"
| lane prep | 准备 |
| lane apply | 安装 |
| check | 备好 Xcode 与 Homebrew | external | prep |
| clone | 克隆仓库并预演 | backend | prep |
| link | 把配置链接进 ~/.config | backend | apply |
| brew | 按 Brewfile 装包 | cloud | apply |
| desktop | 跑 omacosy 安装器 | backend | apply |
| check > clone | |
| clone > link | 预演通过 |
| link > brew | |
| brew > desktop | |

@steps id=install-steps
| prepare | 备好 Xcode 与 Homebrew | 先装 Xcode Command Line Tools 和 Homebrew，再用 `--dry-run` 只看动作。 | install-flow | check |
| link | 把配置链接进 ~/.config | 占位的旧文件移到 `~/.dotfiles-backup/<时间>/`，然后建符号链接。 | install-flow | link |
| brew | 按 Brewfile 装包 | 默认装全部模块，`--modules omacosy,fish` 只装列出的目录。 | install-flow | brew |
| desktop | 跑 omacosy 安装器 | 改 macOS 默认值、加载 LaunchAgent、编译 Swift 辅助程序。 | install-flow | desktop |

## 仓库里有哪些配置？ {#modules}

| 目录 | 内容 | 主要工具 |
| --- | --- | --- |
| `omacosy/` | 桌面本体、主题、状态栏数据源 | AeroSpace、Swift 辅助程序 |
| `fish/` | shell 环境与本地函数 | fish、zoxide、fzf |
| `nvim/` | 编辑器 | lazy.nvim、Telescope、snacks |
| `yazi/` | 文件管理器 | compress、smart-enter 插件 |
| `btop/` | 系统监控 | btop |
| `mpd/` `rmpc/` `beets/` | 本地音乐库与播放 | MPD、rmpc、beets |
| `karabiner/` `linearmouse/` | 键盘映射、鼠标与滚动 | Karabiner-Elements、LinearMouse |
| `gh/` `git/` | GitHub CLI 与全局忽略规则 | gh、git |
| `tern/` | 按焦点切换输入法 | Tern、Luau、Swift |
| `tinycast/` | 系统动作脚本 | Tinycast、Raycast 脚本格式 |
| `assets/` | 截图 | - |

## 桌面层是怎么组合起来的？ {#desktop-layer}

桌面主体是 omacosy 的 vendored 副本。`~/.local/share/omacosy` 指向 `omacosy/src/`，LaunchAgent 也从这里启动。

@architecture id=desktop-stack title="桌面的分工"
| keys | Karabiner 的 Super 键 | security |
| wm | AeroSpace 窗口管理 | backend |
| theme | theme-set 主题入口 | backend |
| bar | 原生状态栏 | frontend |
| apps | Ghostty / yazi / rmpc / Tern | external |
| keys > wm | 窗口快捷键 |
| keys > apps | 直达工具 |
| theme > apps | 写入配色 |
| theme > bar | 换壁纸配色 |

状态栏的数据由 `omacosy/scripts/` 提供：天气、AI 额度、网速、歌词和基金估值。

## 主题和日常快捷键 {#daily}

`theme-set <name>` 切换整套外观，五套可选：Osaka Jade、Catppuccin、Gruvbox、Tokyo Night、Rosé Pine。`Super` 表示按住 Caps Lock，实际发送 `Cmd+Ctrl+Option`。

| 快捷键 | 动作 |
| --- | --- |
| `Super+Enter` | 聚焦终端，没有就启动 |
| `Super+Shift+A` | 回到 Agent 会话 |
| `Super+Shift+S` / `Y` / `D` | 音乐 rmpc / 文件 yazi / 任务 dooit |
| `Super+Shift+T` / `B` | 下一个主题 / 下一张壁纸 |
| `Super+1` 到 `9` | 切换工作区 |
| `Super+Arrow` | 聚焦方向上的窗口 |
| `Super+F` / `W` | 放大窗口 / 关闭窗口 |
| `Super+K` | 打开快捷键速查表 |

## 装之前要知道什么？ {#caveats}

@callout level=warning title="会改动系统设置"
安装器修改 macOS 默认值、加载 LaunchAgent、编译辅助程序并替换配置。被替换的文件备份在 `~/.dotfiles-backup/<时间>/`，系统设置不会回滚。

@callout level=note title="Tern 不在安装范围内"
截图使用的终端 Tern 仍在内测，仓库不安装它。默认终端是 Ghostty，外观和会话流程会和截图不同。

@callout level=note title="个人数据不进仓库"
API 密钥写在 `fish/conf.d/api_keys.local.fish`。基金持仓、位置、耳机名走 gitignored 的 `*.local.*`。
