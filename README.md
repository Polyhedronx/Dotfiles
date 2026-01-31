# Polyhedron 的 Dotfiles

一套现代化的命令行环境配置，专注于开发效率和用户体验。

---

## 特性

- **现代化工具链**：使用 starship、zoxide、fzf、bat、eza 等现代化替代品
- **美观的界面**：Nerd Fonts 字体支持、彩色提示符、语法高亮
- **模块化设计**：配置按功能模块分离，易于维护和扩展
- **跨平台支持**：同时支持 macOS 和 Linux 系统
- **一键安装**：通过自动化脚本安装所有配置和依赖
- **安全卸载**：提供完整的卸载脚本，可恢复原始状态

---

## 快速开始

### 1. 克隆仓库
```bash
git clone https://github.com/Polyhedronx/Dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. 运行安装脚本
```bash
chmod +x setup.sh
./setup.sh
```

### 3. 后续步骤
1. 编辑 `~/.gitconfig.local` 设置你的姓名和邮箱
2. 编辑 `~/.bashrc.local` 添加私有配置（如代理、API密钥等）
3. 重新启动终端或运行 `source ~/.bashrc`
4. 如果需要，在终端设置中启用 Nerd Fonts
5. 运行 `vim` 并执行 `:PlugInstall` 安装插件

---

## 目录架构

```text
dotfiles/
├── bash/                       # 模块化 Bash 配置
│   ├── .bashrc                 # 主配置，如环境变量、历史、路径设置
│   ├── .bash_profile           # 登录 Shell 配置
│   └── .bash_aliases           # 别名和函数定义
├── git/                        # Git 统一配置
│   ├── .gitconfig              # 核心配置
│   └── .gitignore_global       # 全局忽略文件
├── ssh/                        # SSH 配置
│   └── .ssh/
│       └── config              # SSH 客户端配置
├── starship/                   # Starship 提示符配置
│   └── .config/
│       └── starship.toml       # 高度可定制的跨平台提示符
├── tmux/                       # Tmux 终端复用器
│   └── tmux.conf               # 窗口管理、快捷键、主题
├── vim/                        # Vim 编辑器配置
│   └── .vimrc                  # 插件、键映射、主题
├── scripts/                    # 实用脚本库
│   └── setup_font.sh           # Nerd Fonts (JetBrainsMono) 安装脚本
├── install/                    # 依赖包清单
│   ├── Brewfile                # Homebrew 软件列表
│   └── packages.txt            # apt 基础包列表
├── setup.sh                    # 一键安装脚本，自动安装依赖和配置
├── uninstall.sh                # 安全卸载脚本，恢复原始状态
├── README.md                   # 本文档
├── .gitignore                  # 上传 Git 仓库所需要忽略的内容
└── LICENSE                     # 许可证文件
```

---

## 配置详情

### Bash 配置 (`bash/`)
- **`.bashrc`**: 环境变量、路径设置、历史记录增强、现代化工具初始化
- **`.bash_profile`**: 登录 Shell 配置，加载 `.bashrc`
- **`.bash_aliases`**: 常用别名、函数定义、WSL 特有配置

**特性**:
- 智能目录跳转 (zoxide)
- 模糊搜索 (fzf)
- 现代化提示符 (starship)
- 彩色输出和语法高亮
- WSL 代理和剪贴板集成

### Git 配置 (`git/`)
- **`.gitconfig`**: 用户配置、别名、颜色主题、编辑器设置
- **`.gitignore_global`**: 全局忽略规则 (`.DS_Store`, `.idea/`, `*.log` 等)

**特性**:
- 美观的 `git lg` 日志视图
- 智能自动补全
- 安全的行尾换行符处理
- 自动设置上游分支

### SSH 配置 (`ssh/`)
- **`.ssh/config`**: SSH 客户端配置，支持别名、跳板机、连接复用

**特性**:
- GitHub 多账号支持
- 连接保持和压缩
- 安全的密钥管理
- 代理跳转配置

### Starship 提示符 (`starship/`)
- **`.config/starship.toml`**: 高度可定制的跨平台提示符

**特性**:
- 实时 Git 状态显示
- 编程语言版本提示
- 系统信息显示
- 自定义符号和颜色

### Tmux 配置 (`tmux/`)
- **`tmux.conf`**: 终端复用器配置

**特性**:
- Vim 风格快捷键
- 美观的状态栏主题
- 鼠标支持
- 面板和窗口管理优化

### Vim 配置 (`vim/`)
- **`.vimrc`**: 编辑器配置

**特性**:
- vim-plug 插件管理器
- Everforest/Nord 主题
- 智能缩进和语法高亮
- 实用键映射和快捷键

---

## 软件包清单

### Homebrew
```bash
# Shell 增强
starship      # 现代化提示符
zoxide        # 智能目录跳转
fzf           # 模糊搜索

# 命令行替代品
eza           # ls 替代品 (支持图标)
bat           # cat 替代品 (语法高亮)
ripgrep       # grep 替代品 (超高速)
fd            # find 替代品 (语法友好)
tldr          # man 页面简化版

# Git 工具
git-delta     # 增强的 diff 查看器
lazygit       # Git 终端 UI

# 开发环境
nvm           # Node.js 版本管理
pyenv         # Python 版本管理
jq            # JSON 处理工具
yq            # YAML/XML/TOML 处理工具

# 系统工具
btop          # 系统监控
lazydocker    # Docker 终端 UI
trash-cli     # 安全的 rm 替代品
```

### apt
```bash
# 核心构建工具
build-essential  # 编译工具链
git              # 版本控制
curl/wget        # 下载工具
unzip/zip        # 压缩工具

# Shell 环境
tmux             # 终端复用器
stow             # dotfiles 管理
bash-completion  # Bash 自动补全
fontconfig       # 字体管理

# 系统工具
net-tools        # 网络工具
file             # 文件类型识别
xclip            # 剪贴板访问

# Docker 环境
docker.io
docker-compose-plugin
ca-certificates
gnupg
```

**注意**: Linux 系统也会安装 Homebrew 来管理现代化工具 (starship, zoxide, fzf 等)。

---

## 使用方法

### 安装
```bash
# 1. 克隆仓库
git clone https://github.com/Polyhedronx/Dotfiles.git ~/dotfiles
cd ~/dotfiles

# 2. 运行安装脚本
chmod +x setup.sh
./setup.sh

# 3. 按照提示操作
```

### 卸载
```bash
# 运行卸载脚本
./uninstall.sh

# 按照提示选择操作:
# - 是否恢复备份文件
# - 是否卸载软件包
# - 是否删除字体
# - 是否删除本地配置
```

### 常用命令
```bash
# 重新加载 Bash 配置
source ~/.bashrc

# 快速跳转到常用目录 (zoxide)
z 目录名

# 模糊搜索文件和内容 (fzf)
# 按 Ctrl+T 搜索文件，按 Ctrl+R 搜索历史

# 查看 Git 状态 (lazygit)
lazygit

# 系统监控 (btop)
btop
```

---

## 脚本说明

### `setup.sh`
自动化安装脚本，功能包括:
1. **操作系统检测** (macOS/Linux)
2. **依赖包安装** (通过包管理器)
3. **符号链接创建** (配置文件链接到 `$HOME`)
4. **现有文件备份** (自动创建 `.backup.*` 文件)
5. **额外工具安装** (可选安装 Nerd Fonts)
6. **本地配置模板** (创建 `.gitconfig.local`, `.bashrc.local`)

### `uninstall.sh`
安全卸载脚本，功能包括:
1. **符号链接移除** (仅移除指向 dotfiles 的链接)
2. **备份恢复** (可选恢复原始配置文件)
3. **环境变量清理** (移除 Homebrew 环境变量)
4. **软件包卸载** (可选卸载通过 dotfiles 安装的软件)
5. **字体清理** (可选删除 Nerd Fonts)
6. **本地配置清理** (可选删除本地配置文件)

### `scripts/setup_font.sh`
Nerd Fonts 安装脚本:
- 自动检测操作系统 (macOS/Linux)
- 下载 JetBrainsMono Nerd Font
- 安装到系统字体目录
- Linux 系统自动刷新字体缓存

---

## 问题

### Q1: 安装脚本会覆盖我的现有配置吗？
**A1**: 不会。安装前会备份现有文件 (创建 `.backup.年月日_时分秒` 文件)，如需恢复可运行卸载脚本。

### Q2: 如何自定义配置？
**A2**: 有两种方式:

1. **本地配置文件**: 编辑 `~/.bashrc.local` 或 `~/.gitconfig.local`
2. **直接修改**: 编辑 dotfiles 目录中的配置文件，然后重新运行 `./setup.sh`

### Q3: Linux 系统为什么要用 Homebrew？
**A**3: Homebrew 提供了统一的包管理体验，可以安装 starship、zoxide、fzf 等现代化工具，这些工具在 apt 仓库中可能版本较旧或不存在。

### Q4: 如何更新 dotfiles？
**A4**:

```bash
cd ~/dotfiles
git pull origin main
./setup.sh
```

### Q5: 卸载后如何完全清理？
**A5**: 运行 `./uninstall.sh` 并选择所有卸载选项，然后手动删除 `~/dotfiles` 目录。

---

## 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

---

## 致谢

- [Starship](https://starship.rs/) - 跨平台提示符
- [zoxide](https://github.com/ajeetdsouza/zoxide) - 智能目录跳转
- [fzf](https://github.com/junegunn/fzf) - 命令行模糊搜索
- [Nerd Fonts](https://www.nerdfonts.com/) - 编程字体
