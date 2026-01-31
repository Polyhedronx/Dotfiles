#!/bin/bash

# ==============================================================================
# Dotfiles 卸载脚本
# 作者: Polyhedron
# 日期: 2026-01-31
# 描述: 卸载 dotfiles 配置，移除符号链接，可选恢复备份和卸载软件
# 注意: 卸载软件可能会影响其他用途，请谨慎选择
# ==============================================================================

set -e

# 获取脚本所在目录，即 dotfiles 根目录
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 颜色输出函数
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# 检查文件是否是符号链接并指向 dotfiles 目录
is_dotfiles_symlink() {
    local file="$1"
    if [ -L "$file" ]; then
        local target="$(readlink -f "$file" 2>/dev/null || readlink "$file")"
        if [[ "$target" == "$DOTFILES_DIR"* ]]; then
            return 0  # 是指向 dotfiles 的符号链接
        fi
    fi
    return 1
}

# 移除 dotfiles 的符号链接
remove_symlink_if_dotfiles() {
    local file="$1"
    local description="$2"

    if is_dotfiles_symlink "$file"; then
        info "移除符号链接: $description ($file)"
        rm -f "$file"
        success "已移除: $description"
        return 0
    elif [ -L "$file" ]; then
        warning "符号链接 $file 不是指向 dotfiles，跳过"
        return 1
    elif [ -e "$file" ]; then
        info "$file 不是符号链接，跳过"
        return 1
    else
        info "$file 不存在，跳过"
        return 1
    fi
}

# 恢复备份文件
restore_backup() {
    local file="$1"
    local description="$2"
    local backup_pattern="${file}.backup.*"

    # 查找最新的备份文件
    local latest_backup="$(ls -t $backup_pattern 2>/dev/null | head -1)"

    if [ -n "$latest_backup" ] && [ -f "$latest_backup" ]; then
        info "恢复备份: $description ($latest_backup -> $file)"
        cp -f "$latest_backup" "$file"
        success "已恢复 $description 从备份"
        # 可选：删除备份文件
        # rm -f "$latest_backup"
    else
        info "未找到 $description 的备份文件"
    fi
}

# 从文件中移除包含特定模式的行
remove_lines_from_file() {
    local file="$1"
    local pattern="$2"
    local description="$3"

    if [ ! -f "$file" ]; then
        info "文件 $file 不存在，跳过 $description"
        return 1
    fi

    if grep -q "$pattern" "$file" 2>/dev/null; then
        info "从 $file 中移除 $description"
        # 使用临时文件来安全地移除行
        local temp_file="$(mktemp)"
        grep -v "$pattern" "$file" > "$temp_file"

        # 检查文件是否被修改
        if ! diff "$file" "$temp_file" >/dev/null; then
            mv "$temp_file" "$file"
            success "已从 $file 中移除 $description"
        else
            rm -f "$temp_file"
            info "$description 未找到，跳过"
        fi
    else
        info "$description 未在 $file 中找到，跳过"
    fi
}

# 卸载通过包管理器安装的软件
uninstall_packages() {
    local os="$1"

    info "开始卸载通过包管理器安装的软件..."

    if [ "$os" = "macOS" ]; then
        # 卸载 Brewfile 中的包
        if command_exists brew && [ -f "$DOTFILES_DIR/install/Brewfile" ]; then
            info "正在卸载 Brewfile 中的包..."
            brew bundle cleanup --force --file="$DOTFILES_DIR/install/Brewfile"
            success "Brewfile 包卸载完成"
        else
            info "Homebrew 未安装或 Brewfile 未找到，跳过卸载"
        fi

    elif [ "$os" = "Linux" ]; then
        # 注意：Linux 上同时使用了 apt 和 Homebrew
        # 这里只卸载通过 Homebrew 安装的包，不卸载系统包

        # 卸载 Brewfile 中的包
        if command_exists brew && [ -f "$DOTFILES_DIR/install/Brewfile" ]; then
            info "正在卸载通过 Homebrew 安装的包..."
            brew bundle cleanup --force --file="$DOTFILES_DIR/install/Brewfile"
            success "Homebrew 包卸载完成"
        else
            info "Homebrew 未安装或 Brewfile 未找到，跳过卸载"
        fi

        # 注意：不卸载通过 apt 安装的系统包，因为可能被其他程序使用
        warning "通过 apt 安装的系统包未卸载（git, tmux, vim 等）"
        warning "如果需要卸载，请手动执行: sudo apt remove [package-name]"
    else
        warning "未知操作系统，跳过软件卸载"
    fi
}

# 清理安装的字体
cleanup_fonts() {
    info "清理安装的字体..."

    read -p "是否要删除通过 dotfiles 安装的 Nerd Fonts (JetBrainsMono)? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # 检测操作系统
        local os="$(detect_os)"

        if [ "$os" = "macOS" ]; then
            local font_dir="$HOME/Library/Fonts/JetBrainsMono"
        elif [ "$os" = "Linux" ]; then
            local font_dir="$HOME/.local/share/fonts/JetBrainsMono"
        else
            warning "未知操作系统，跳过字体清理"
            return 1
        fi

        if [ -d "$font_dir" ]; then
            info "删除字体目录: $font_dir"
            rm -rf "$font_dir"
            success "已删除字体目录"

            # Linux 需要刷新字体缓存
            if [ "$os" = "Linux" ] && command_exists fc-cache; then
                info "刷新字体缓存..."
                fc-cache -fv > /dev/null 2>&1 || true
            fi
        else
            info "字体目录不存在: $font_dir"
        fi
    else
        info "保留字体"
    fi
}

# 清理本地配置文件
cleanup_local_configs() {
    info "清理本地配置文件..."

    # 可选：删除本地配置文件
    read -p "是否要删除本地配置文件 (~/.gitconfig.local, ~/.bashrc.local)? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if [ -f ~/.gitconfig.local ]; then
            rm -f ~/.gitconfig.local
            info "已删除 ~/.gitconfig.local"
        fi

        if [ -f ~/.bashrc.local ]; then
            rm -f ~/.bashrc.local
            info "已删除 ~/.bashrc.local"
        fi
    else
        info "保留本地配置文件"
    fi
}

# 主卸载函数
main() {
    info "开始卸载 dotfiles 配置..."
    info "Dotfiles 目录: $DOTFILES_DIR"

    # 检测操作系统
    OS=$(detect_os)
    info "检测到操作系统: $OS"

    if [ "$OS" = "UNKNOWN" ]; then
        error "不支持的操作系统"
        exit 1
    fi

    # 询问是否继续
    read -p "是否继续卸载? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "卸载已取消"
        exit 0
    fi

    # 1. 移除符号链接
    info "正在移除符号链接..."

    # Bash 配置
    remove_symlink_if_dotfiles ~/.bashrc "Bash 配置"
    remove_symlink_if_dotfiles ~/.bash_profile "Bash 登录配置"
    remove_symlink_if_dotfiles ~/.bash_aliases "Bash 别名"

    # Git 配置
    remove_symlink_if_dotfiles ~/.gitconfig "Git 配置"
    remove_symlink_if_dotfiles ~/.gitignore_global "全局 Git 忽略文件"

    # SSH 配置
    remove_symlink_if_dotfiles ~/.ssh/config "SSH 配置"

    # Starship 配置
    remove_symlink_if_dotfiles ~/.config/starship.toml "Starship 配置"

    # Tmux 配置
    remove_symlink_if_dotfiles ~/.tmux.conf "Tmux 配置"

    # Vim 配置
    remove_symlink_if_dotfiles ~/.vimrc "Vim 配置"

    # 2. 询问是否恢复备份
    read -p "是否要恢复备份文件? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        info "正在恢复备份文件..."
        restore_backup ~/.bashrc "Bash 配置"
        restore_backup ~/.bash_profile "Bash 登录配置"
        restore_backup ~/.gitconfig "Git 配置"
        restore_backup ~/.ssh/config "SSH 配置"
        restore_backup ~/.config/starship.toml "Starship 配置"
        restore_backup ~/.tmux.conf "Tmux 配置"
        restore_backup ~/.vimrc "Vim 配置"
    fi

    # 3. 清理可能添加的 Homebrew 环境变量
    info "清理可能添加的 Homebrew 环境变量..."

    if [ "$OS" = "macOS" ]; then
        # macOS 可能在 ~/.zprofile 中添加了 Homebrew 环境变量
        if [ -f ~/.zprofile ]; then
            local brew_pattern_mac="eval.*brew shellenv"
            remove_lines_from_file ~/.zprofile "$brew_pattern_mac" "Homebrew 环境变量 (macOS)"
        fi
    elif [ "$OS" = "Linux" ]; then
        # Linux 可能在 ~/.bashrc 中添加了 Homebrew 环境变量
        if [ -f ~/.bashrc ]; then
            local brew_pattern_linux="eval.*brew shellenv"
            remove_lines_from_file ~/.bashrc "$brew_pattern_linux" "Homebrew 环境变量 (Linux)"
        fi
    fi

    # 4. 询问是否卸载软件
    info "注意：以下是通过 dotfiles 安装的软件，但可能被其他配置使用"
    echo "  - macOS/Linux: Brewfile 中的所有工具 (starship, zoxide, fzf, bat, eza 等)"
    echo "  - Linux: packages.txt 中的系统包 (git, tmux, vim, 编译工具等)"

    read -p "是否要卸载这些软件? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        uninstall_packages "$OS"
    else
        info "跳过软件卸载"
    fi

    # 5. 可选：清理安装的字体
    cleanup_fonts

    # 6. 清理本地配置文件
    cleanup_local_configs

    success "卸载完成！"
    info "=============================================="
    info "注意:"
    info "1. 通过 setup.sh 创建的符号链接已移除"
    info "2. 如果选择需要，备份文件已恢复"
    info "3. Homebrew 环境变量已清理"
    info "4. 软件包可能已被选择卸载"
    info "5. 字体可能已被选择删除"
    info "6. 本地配置文件可能已被选择删除"
    info "7. 建议重新打开终端以使更改生效"
    info "=============================================="
}

# 运行主函数
main "$@"
