# .bash_profile
# Bash 登录 shell 配置文件


# 检查 .bashrc 是否存在，如果存在则运行它
if [ -f ~/.bashrc ]; then
    source ~/.bashrc
fi

# 加载别名文件
if [ -f ~/.bash_aliases ]; then
    source ~/.bash_aliases
fi

# 将用户私有的 bin 目录添加到 PATH
if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi
