# .bashrc
# 该文件用于配置 Bash Shell 的行为和环境变量


# 保护与基础检查
# ------------------------------------------------

# 如果不是交互式 Shell，比如 scp 或脚本调用，直接退出
[ -z "$PS1" ] && return


# 环境变量与路径
# ------------------------------------------------

# 语言环境
export LANG="C.UTF-8"
export LC_ALL="C.UTF-8"

# 默认编辑器
export EDITOR='vim'
export VISUAL='vim'

# 加载 Homebrew，兼容 Linux 和 macOS
if [ -d "/home/linuxbrew/.linuxbrew" ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [ -d "/opt/homebrew" ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# 辅助函数：如果目录存在，则添加到 PATH 前面
path_prepend() {
    if [ -d "$1" ] && [[ ":$PATH:" != *":$1:"* ]]; then
        export PATH="$1:$PATH"
    fi
}

# 按优先级添加路径
path_prepend "$HOME/.local/bin"          # 用户私有 bin
path_prepend "$HOME/dotfiles/scripts"    # 脚本库


# Shell 行为与历史
# ------------------------------------------------

# 历史记录增强
HISTSIZE=10000
HISTFILESIZE=20000
HISTTIMEFORMAT="%F %T "
HISTCONTROL=ignoreboth
shopt -s histappend

# 智能目录行为
shopt -s cdspell        # 自动纠正 cd 命令的微小拼写错误
shopt -s checkwinsize   # 每次命令后检查窗口大小 (防止 resize 后显示错乱)
shopt -s globstar       # 开启 ** 递归匹配支持 (如 ls **/*.py)


# 视觉体验
# ------------------------------------------------

# 开启 ls 颜色
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
fi

# 彩色 Man Pages
export LESS_TERMCAP_mb=$'\E[01;31m'      # 开始闪烁
export LESS_TERMCAP_md=$'\E[01;31m'      # 开始粗体
export LESS_TERMCAP_me=$'\E[0m'          # 结束模式
export LESS_TERMCAP_so=$'\E[01;44;33m'   # 开始 standout
export LESS_TERMCAP_se=$'\E[0m'          # 结束 standout
export LESS_TERMCAP_us=$'\E[01;32m'      # 开始下划线
export LESS_TERMCAP_ue=$'\E[0m'          # 结束下划线


# 现代化工具初始化
# ------------------------------------------------

# Starship 提示符
if command -v starship &> /dev/null; then
    eval "$(starship init bash)"
fi

# Zoxide 智能 cd
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init bash)"
fi

# FZF 模糊搜索
if [ -f ~/.fzf.bash ]; then
    source ~/.fzf.bash

    # 检测 bat 或 batcat 用于预览
    _BAT_CMD="cat"
    if command -v bat &> /dev/null; then _BAT_CMD="bat"; fi
    if command -v batcat &> /dev/null; then _BAT_CMD="batcat"; fi

    # FZF 默认配置：使用 bat 预览文件内容
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --preview '[[ -f {} ]] && $_BAT_CMD --color=always --style=numbers --line-range :500 {} || echo {}'"

    # ，让 fzf 使用 fd,更快，且忽略 .gitignore
    if command -v fd &> /dev/null; then
        export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi
fi


# 模块化加载
# ------------------------------------------------

# 加载别名
[ -f ~/.bash_aliases ] && . ~/.bash_aliases

# 加载函数
[ -f ~/.bash_functions ] && . ~/.bash_functions

# 加载私密 / 本地配置，比如公司内部代理、API Key
# 注意：.bashrc.local 应该被添加到 .gitignore 中
[ -f ~/.bashrc.local ] && . ~/.bashrc.local

# 清理辅助函数
unset -f path_prepend
