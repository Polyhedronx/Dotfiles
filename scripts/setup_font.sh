#!/bin/bash
# setup_font.sh
# 用于安装 Nerd Font (JetBrainsMono) 字体的脚本
# 运行前 chmod +x scripts/setup_font.sh 赋予权限

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}开始安装 Nerd Font (JetBrainsMono)...${NC}"


# 1. 确定安装路径
# ------------------------------------------------
if [[ "$(uname)" == "Darwin" ]]; then
    # macOS
    FONT_DIR="$HOME/Library/Fonts"
else
    # Linux
    FONT_DIR="$HOME/.local/share/fonts"
fi

# 如果不存在，创建目录
mkdir -p "$FONT_DIR"


# 2. 检查是否已经安装
# ------------------------------------------------
if [ -d "$FONT_DIR/JetBrainsMono" ]; then
    echo -e "${GREEN}JetBrainsMono Nerd Font 似乎已经安装过了。${NC}"
    read -p "是否重新安装? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi


# 3. 下载字体
# ------------------------------------------------
TEMP_DIR=$(mktemp -d)
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

echo -e "${BLUE}正在从 GitHub 下载字体压缩包...${NC}"
if ! curl -L "$FONT_URL" -o "$TEMP_DIR/JetBrainsMono.zip"; then
    echo -e "${RED}下载失败，请检查网络连接或代理设置。${NC}"
    exit 1
fi


# 4. 解压并安装
# ------------------------------------------------
echo -e "${BLUE}正在解压并移动字体到: $FONT_DIR${NC}"
unzip -o "$TEMP_DIR/JetBrainsMono.zip" -d "$TEMP_DIR/extracted"

# 只移动 .ttf 和 .otf 文件
mkdir -p "$FONT_DIR/JetBrainsMono"
find "$TEMP_DIR/extracted" -name "*Nerd Font*.ttf" -exec cp {} "$FONT_DIR/JetBrainsMono/" \;
find "$TEMP_DIR/extracted" -name "*Nerd Font*.otf" -exec cp {} "$FONT_DIR/JetBrainsMono/" \;


# 5. 刷新系统字体缓存，仅限 Linux
# ------------------------------------------------
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${BLUE}正在刷新 Linux 字体缓存...${NC}"
    if command -v fc-cache &> /dev/null; then
        fc-cache -fv "$FONT_DIR" > /dev/null
    else
        echo -e "${RED}未找到 fc-cache 命令，请手动安装 fontconfig 以刷新缓存。${NC}"
    fi
fi


# 6. 清理临时文件
# ------------------------------------------------
rm -rf "$TEMP_DIR"

echo -e "${GREEN}--------------------------------------------------${NC}"
echo -e "${GREEN}字体安装完成！${NC}"
echo -e "${BLUE}重要提示：${NC}"
echo -e "1. 请在你的终端设置 (Windows Terminal / iTerm2 / WezTerm) 中"
echo -e "   将字体更改为: ${GREEN}JetBrainsMono Nerd Font${NC}"
echo -e "2. 只有在终端软件中设置了该字体，Starship 图标才会正常显示。"
echo -e "${GREEN}--------------------------------------------------${NC}"
