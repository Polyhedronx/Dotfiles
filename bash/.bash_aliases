# .bash_aliases
# 该文件用于存放 Bash 别名和函数，供 .bashrc 加载


# 常用别名
# ------------------------------------------------

# 允许 sudo 使用别名
alias sudo='sudo '

# 安全操作
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# 目录操作
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -='cd -'

# grep 自动显示行号
alias grep='grep --color=auto --line-number'
alias diff='diff --color=auto'

# 格式化输出 PATH，方便排查路径问题
alias path='echo -e ${PATH//:/\\n}'

# 快速更新系统
alias update='sudo apt update && sudo apt upgrade -y'

# 重载 Bash 配置
alias reload='source ~/.bashrc && echo "Bash config reloaded."'

# Docker
alias d='docker'
alias dps='docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dc='docker-compose'


# 常用函数
# ------------------------------------------------

# mkcd: 创建文件夹并直接进入
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# extract: 万能解压，不用记 tar xvf, unzip 那些参数了
extract() {
    if [ -f $1 ] ; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)           echo "'$1' 无法识别的压缩格式" ;;
        esac
    else
        echo "'$1' 是个无效文件"
    fi
}


# 效率软件别名
# ------------------------------------------------

# Bat：
if command -v bat &> /dev/null; then
    alias cat='bat --paging=never'
    alias b='bat'
elif command -v batcat &> /dev/null; then
    alias cat='batcat --paging=never'
    alias b='batcat'
fi

# eza：
if command -v eza &> /dev/null; then
    alias ls='eza --icons'
    alias ll='eza -lh --icons --git -a'
    alias la='eza -a --icons'
    alias lt='eza --tree --level=2 --icons'
else
    alias ls='ls --color=auto'
    alias ll='ls -alF --color=auto'
    alias la='ls -A --color=auto'
fi

# tldr：
[ -x "$(command -v tldr)" ] && alias help='tldr'


# WSL 特有
# ------------------------------------------------

# 默认代理地址
PROXY_HOST="http://127.0.0.1:7890"

# 设置代理开关的别名
proxy() {
    export http_proxy="$PROXY_HOST"
    export https_proxy="$PROXY_HOST"
    export all_proxy="socks5://127.0.0.1:7890"
    echo "代理已开启: $PROXY_HOST"
}

unproxy() {
    unset http_proxy https_proxy all_proxy
    echo "代理已关闭"
}

# 把文件内容拷贝到 Windows 剪贴板，自动将 UTF-8 转为 GBK 再复制，-c 表示忽略无法转换的字符防止报错。
# 用法类似：cat file.txt | clip
alias clip='iconv -c -f utf-8 -t gbk | clip.exe'

# 用 Windows 资源管理器打开当前目录
alias open='explorer.exe .'

# 查看当前监听端口
alias ports='netstat -tulanp'

# 获取本机 IP 地址
myip() {
    echo "Internal: $(hostname -I | awk '{print $1}')"
    echo "External: $(curl -s https://ifconfig.me)"
}
