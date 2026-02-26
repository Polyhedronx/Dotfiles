#!/bin/bash

# ==============================================================================
# Dotfiles 安装脚本
# 作者: Polyhedron
# 日期: 2026-01-31
# 描述: 自动安装 dotfiles 配置，只通过包管理器安装软件
# 使用：chmod +x setup.sh && ./setup.sh
# ==============================================================================

set -e

# 获取脚本所在目录，即dotfiles 根目录
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 颜色输出函数
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 检查命令是否存在
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# 检测操作系统
detect_os() {
    case "$(uname -s)" in
        Darwin*)    OS="macOS" ;;
        Linux*)     OS="Linux" ;;
        *)          OS="UNKNOWN" ;;
    esac
    echo "$OS"
}

# 备份现有文件
backup_file() {
    local file="$1"
    if [ -e "$file" ] && [ ! -L "$file" ]; then
        local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
        info "备份现有文件: $file -> $backup"
        cp -f "$file" "$backup"
    fi
}

# 创建符号链接
create_symlink() {
    local source="$1"
    local target="$2"
    local description="$3"

    if [ ! -e "$source" ]; then
        warning "源文件不存在: $source，跳过 $description"
        return 1
    fi

    # 如果目标已存在且不是符号链接，则备份
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        backup_file "$target"
    fi

    # 如果目标已经是正确的符号链接，则跳过
    if [ -L "$target" ] && [ "$(readlink -f "$target" 2>/dev/null || readlink "$target")" = "$source" ]; then
        info "$description 已正确链接，跳过"
        return 0
    fi

    # 创建目需要的目录
    mkdir -p "$(dirname "$target")"

    # 移除现有链接或文件
    rm -f "$target"

    # 创建符号链接
    ln -sf "$source" "$target"
    success "已创建符号链接: $description"
}

# 安装依赖包
install_dependencies() {
    local os="$1"

    info "开始安装依赖包..."

    if [ "$os" = "macOS" ]; then
        # 检查 Homebrew
        if ! command_exists brew; then
            info "Homebrew 未安装，正在安装..."
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

            # 配置环境变量（针对 Apple Silicon 和 Intel）
            if [[ "$(uname -m)" == "arm64" ]]; then
                echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
                eval "$(/opt/homebrew/bin/brew shellenv)"
            else
                echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
                eval "$(/usr/local/bin/brew shellenv)"
            fi
        fi

        # 安装 Brewfile 中的包
        if [ -f "$DOTFILES_DIR/install/Brewfile" ]; then
            info "正在安装 Brewfile 中的包..."
            brew bundle --file="$DOTFILES_DIR/install/Brewfile"
            success "Brewfile 包安装完成"
        else
            warning "Brewfile 未找到"
        fi

    elif [ "$os" = "Linux" ]; then
        # 更新包列表并安装系统基础包
        info "更新包列表并安装系统基础包..."
        sudo apt update

        # 安装 packages.txt 中的包
        if [ -f "$DOTFILES_DIR/install/packages.txt" ]; then
            info "正在安装 packages.txt 中的包..."
            grep -v '#' packages.txt | xargs sudo apt install -y < "$DOTFILES_DIR/install/packages.txt"
            success "packages.txt 包安装完成"
        else
            warning "packages.txt 未找到"
        fi

        # 安装 Homebrew for Linux
        if ! command_exists brew; then
            info "Homebrew 未安装，正在安装 Homebrew for Linux..."
            NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

            # 配置 Homebrew 环境变量
            if [ -d "/home/linuxbrew/.linuxbrew" ]; then
                eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
                echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
            elif [ -d "$HOME/.linuxbrew" ]; then
                eval "$($HOME/.linuxbrew/bin/brew shellenv)"
                echo 'eval "$($HOME/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
            fi
        fi

        # 安装 Brewfile 中的包
        if [ -f "$DOTFILES_DIR/install/Brewfile" ]; then
            info "正在安装 Brewfile 中的包..."
            brew bundle --file="$DOTFILES_DIR/install/Brewfile"
            success "Brewfile 包安装完成"
        else
            warning "Brewfile 未找到"
        fi
    else
        warning "未知操作系统，跳过依赖安装"
    fi
}

# 安装 Nerd Fonts
install_fonts() {
    read -p "是否要安装 Nerd Fonts (JetBrainsMono)? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if [ -f "$DOTFILES_DIR/scripts/setup_font.sh" ]; then
            info "正在安装 Nerd Fonts..."
            chmod +x "$DOTFILES_DIR/scripts/setup_font.sh"
            "$DOTFILES_DIR/scripts/setup_font.sh"
        else
            warning "setup_font.sh 未找到"
        fi
    fi
}

# 创建本地配置文件模板
create_local_configs() {
    # 创建 .gitconfig.local 模板
    if [ ! -f ~/.gitconfig.local ]; then
        info "创建 .gitconfig.local 模板..."
        cat > ~/.gitconfig.local << 'EOF'
# 本地 Git 配置 (不会被提交到仓库)
# 请填写你的个人信息

[user]
    name = Your Name
    email = your.email@example.com

# 可选的私有配置
#[github]
#    token = your_github_token_here
EOF
        warning "请编辑 ~/.gitconfig.local 设置你的姓名和邮箱"
    else
        info "~/.gitconfig.local 已存在，跳过"
    fi

    # 创建 .bashrc.local 模板
    if [ ! -f ~/.bashrc.local ]; then
        info "创建 .bashrc.local 模板..."
        cat > ~/.bashrc.local << 'EOF'
# 本地 Bash 配置 (不会被提交到仓库)
# 用于存放私有配置，如代理设置、API keys 等

# 示例: 设置代理
# export http_proxy="http://proxy.example.com:8080"
# export https_proxy="http://proxy.example.com:8080"

# 示例: 设置私有环境变量
# export MY_API_KEY="your_api_key_here"
EOF
        info "~/.bashrc.local 已创建，可用于私有配置"
    else
        info "~/.bashrc.local 已存在，跳过"
    fi
}

# 验证安装的工具
verify_installations() {
    info "验证工具安装情况..."

    local tools=("git" "tmux" "vim" "bat" "eza" "ripgrep" "fd" "fzf" "zoxide" "starship")
    local missing_tools=()

    for tool in "${tools[@]}"; do
        if command_exists "$tool"; then
            info "✓ $tool 已安装"
        else
            warning "✗ $tool 未安装"
            missing_tools+=("$tool")
        fi
    done

    if [ ${#missing_tools[@]} -gt 0 ]; then
        warning "以下工具未安装: ${missing_tools[*]}"
        warning "请检查 Brewfile/packages.txt 配置"
    else
        success "所有工具安装成功"
    fi
}

# 主安装函数
main() {
    info "开始安装 dotfiles 配置..."
    info "Dotfiles 目录: $DOTFILES_DIR"

    # 检测操作系统
    OS=$(detect_os)
    info "检测到操作系统: $OS"

    if [ "$OS" = "UNKNOWN" ]; then
        error "不支持的操作系统"
        exit 1
    fi

    # 询问是否继续
    read -p "是否继续安装? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "安装已取消"
        exit 0
    fi

    # 1. 通过 apt 和 Homebrew 安装依赖包
    install_dependencies "$OS"

    # 2. 创建符号链接
    info "正在创建符号链接..."

    # Bash 配置
    create_symlink "$DOTFILES_DIR/bash/.bashrc" ~/.bashrc "Bash 配置"
    create_symlink "$DOTFILES_DIR/bash/.bash_profile" ~/.bash_profile "Bash 登录配置"
    create_symlink "$DOTFILES_DIR/bash/.bash_aliases" ~/.bash_aliases "Bash 别名"

    # Git 配置
    create_symlink "$DOTFILES_DIR/git/.gitconfig" ~/.gitconfig "Git 配置"
    create_symlink "$DOTFILES_DIR/git/.gitignore_global" ~/.gitignore_global "全局 Git 忽略文件"

    # SSH 配置
    if [ ! -d ~/.ssh ]; then
        mkdir -p ~/.ssh
        chmod 700 ~/.ssh
    fi
    create_symlink "$DOTFILES_DIR/ssh/.ssh/config" ~/.ssh/config "SSH 配置"

    # Starship 配置
    create_symlink "$DOTFILES_DIR/starship/.config/starship.toml" ~/.config/starship.toml "Starship 配置"

    # Tmux 配置
    create_symlink "$DOTFILES_DIR/tmux/tmux.conf" ~/.tmux.conf "Tmux 配置"

    # Vim 配置
    create_symlink "$DOTFILES_DIR/vim/.vimrc" ~/.vimrc "Vim 配置"

    # 3. 安装字体
    install_fonts

    # 4. 创建本地配置文件模板
    create_local_configs

    # 5. 验证安装
    verify_installations

    # 6. 重新加载 Bash 配置
    if [ -f ~/.bashrc ]; then
        source ~/.bashrc 2>/dev/null || true
    fi

    success "安装完成！"
    info "=============================================="
    info "接下来需要手动执行的步骤:"
    info "1. 编辑 ~/.gitconfig.local 设置你的姓名和邮箱"
    info "2. 如果需要，编辑 ~/.bashrc.local 添加私有配置"
    info "3. 重新启动终端或运行: source ~/.bashrc"
    info "4. 如果已安装，在终端设置中启用 Nerd Fonts"
    info "5. 运行 vim 并执行 :PlugInstall 安装插件"
    info "=============================================="
}

# 运行主函数
main "$@"
