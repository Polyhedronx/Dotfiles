" ==============================================================================
" Vim 个性化配置
" ==============================================================================


" 1. 基础设置和插件
" ------------------------------------------------

" 设置命令历史记录条数
set history=500

" 开启文件类型检测、插件支持和缩进支持
filetype plugin on
filetype indent on

" 当文件在外部被修改时，自动重新读取
set autoread
au FocusGained,BufEnter * silent! checktime

" 定义快捷键前缀，默认为反斜杠，这里设为逗号
let mapleader = ","

" 快速保存：按下 ,w 即可保存
nmap <leader>w :w!<cr>

" 以 sudo 权限保存文件，处理没权限保存的尴尬
" 使用方法：输入 :W
command! W execute 'w !sudo tee % > /dev/null' <bar> edit!

" 使用 vim-plug 作为插件管理器

call plug#begin('~/.vim/plugged')

Plug 'sainnhe/everforest'   " Everforest 森林般柔和
Plug 'nordtheme/vim'        " Nord 冷淡风
Plug 'joshdick/onedark.vim' " One Dark 现代感

call plug#end()


" 2. 用户界面
" ------------------------------------------------

" 垂直滚动时，光标距离顶部/底部至少保留 7 行
set so=7

" 避免在 Windows 中文环境下出现乱码
let $LANG='en'
set langmenu=en
source $VIMRUNTIME/delmenu.vim
source $VIMRUNTIME/menu.vim

" 开启通配符菜单:按下 Tab 键补全命令时的菜单
set wildmenu

" 补全命令时忽略这些后缀的文件
set wildignore=*.o,*~,*.pyc
if has("win16") || has("win32")
    set wildignore+=.git\*,.hg\*,.svn\*
else
    set wildignore+=*/.git/*,*/.hg/*,*/.svn/*,*/.DS_Store
endif

" 总是显示当前光标行列
set ruler

" 底部命令行高度设为 1
set cmdheight=1

" 当缓冲区被弃用、切换时隐藏它而不退出
set hid

" 优化退格键行为，使其能删掉换行符、缩进等
set backspace=eol,start,indent
set whichwrap+=<,>,h,l

" 搜索设置：忽略大小写，但如果输入大写字母则智能匹配
set ignorecase
set smartcase

" 高亮显示搜索结果
set hlsearch

" 边输入边跳转到匹配点
set incsearch

" 执行宏时不要重画屏幕，以提高性能
set lazyredraw

" 开启正则模式的 'magic' 属性，方便使用正则表达式
set magic

" 显示匹配的括号，括号高亮时间为 0.2 秒
set showmatch
set mat=2

" 关闭所有的错误响铃
set noerrorbells
set novisualbell
set t_vb=
set tm=500

" 左侧预留 1 列的边距，方便看折叠或标记
set foldcolumn=1


" 3. 显示与颜色
" ------------------------------------------------

" 开启语法高亮
syntax enable

" 设置正则表达式引擎
set regexpengine=0

" 开启 24 位真彩色支持
if (has("termguicolors"))
    set termguicolors
endif

" 尝试加载 Everforest
let g:everforest_background = 'soft' " 设置为 soft 模式，最柔和
let g:everforest_enable_italic = 1   " 开启斜体
try
    colorscheme everforest
catch
    colorscheme desert
endtry

" 背景设为深色
set background=dark

" 字符编码与文件格式
set encoding=utf8
set ffs=unix,dos,mac " 识别换行符顺序


" 4. 备份与文件处理
" ------------------------------------------------

" 禁用备份和交换文件，现代机器通常不需要，频繁写磁盘会慢
set nobackup
set nowb
set noswapfile


" 5. 文本缩进和排版
" ------------------------------------------------

" 将 Tab 替换为空格
set expandtab

" 智能 Tab 键支持
set smarttab

" 1 个 Tab 等于 4 个空格
set shiftwidth=4
set tabstop=4

" 设置自动折行
set lbr
set tw=500
set ai
set si
set wrap


" 6. 移动、窗口与标签页管理
" ------------------------------------------------

" 空格键直接进入搜索 (/)，Ctrl+空格 向上搜索 (?)
map <space> /
map <C-space> ?

" ,<Enter> 清除当前的搜索高亮
map <silent> <leader><cr> :noh<cr>

" 使用 Ctrl + hjkl 在不同窗口间快速跳转
map <C-j> <C-W>j
map <C-k> <C-W>k
map <C-h> <C-W>h
map <C-l> <C-W>l

" 关闭缓冲区/标签页的操作
map <leader>bd :Bclose<cr>:tabclose<cr>gT
map <leader>ba :bufdo bd<cr>

" 快速切换缓冲区 (Buffer)
map <leader>l :bnext<cr>
map <leader>h :bprevious<cr>

" 标签页 (Tab) 管理
map <leader>tn :tabnew<cr>   " 新建标签
map <leader>to :tabonly<cr>  " 只保留当前标签
map <leader>tc :tabclose<cr> " 关闭当前标签
map <leader>tm :tabmove      " 移动标签

" 在两个标签页之间反复跳转 (类似 Alt-Tab)
let g:lasttab = 1
nmap <leader>tl :exe "tabn ".g:lasttab<CR>
au TabLeave * let g:lasttab = tabpagenr()

" 快速在当前文件所在的目录下打开新文件
map <leader>te :tabedit <C-r>=escape(expand("%:p:h"), " ")<cr>/

" 切换当前工作目录到当前文件所在的目录
map <leader>cd :cd %:p:h<cr>:pwd<cr>

" 记住上次编辑的位置：重新打开文件时自动跳转到上次退出时的行
au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif


" 7. 状态栏设置
" ------------------------------------------------

" 总是显示状态栏
set laststatus=2

" 状态栏格式定制，显示文件名、修改状态、路径、行号、列号
set statusline=\ %{HasPaste()}%F%m%r%h\ %w\ \ CWD:\ %r%{getcwd()}%h\ \ \ Line:\ %l\ \ Column:\ %c


" 8. 编辑增强映射
" ------------------------------------------------

" 将 0 映射为 ^ (即跳到本行第一个非空白字符，而不是绝对行首)
map 0 ^

" 移动代码块：使用 Alt+j/k (或 Mac 的 Command+j/k) 上下移动当前行或选中的块
nmap <M-j> mz:m+<cr>`z
nmap <M-k> mz:m-2<cr>`z
vmap <M-j> :m'>+<cr>`<my`>mzgv`yo`z
vmap <M-k> :m'<-2<cr>`>my`<mzgv`yo`z

" 保存时自动删除行尾多余的空格 (针对 .txt, .js, .py 等)
fun! CleanExtraSpaces()
    let save_cursor = getpos(".")
    let old_query = getreg('/')
    silent! %s/\s\+$//e
    call setpos('.', save_cursor)
    call setreg('/', old_query)
endfun

if has("autocmd")
    autocmd BufWritePre *.txt,*.js,*.py,*.wiki,*.sh,*.coffee :call CleanExtraSpaces()
endif


" 9. 拼写检查和杂项
" ------------------------------------------------

" ,ss 开关拼写检查
map <leader>ss :setlocal spell!<cr>

" 拼写检查快捷键
map <leader>sn ]s  " 下一个错词
map <leader>sp [s  " 上一个错词
map <leader>sa zg  " 添加到词典
map <leader>s? z=  " 显示修正建议

" 去除 Windows 风格的换行符 (^M)
noremap <Leader>m mmHmt:%s/<C-V><cr>//ge<cr>'tzt'm

" 快速打开临时草稿本 (Scribble)
map <leader>q :e ~/buffer<cr>
map <leader>x :e ~/buffer.md<cr>

" ,pp 切换粘贴模式 (防止从网页粘贴代码时缩进乱掉)
map <leader>pp :setlocal paste!<cr>

" 返回插件状态，如果开启了粘贴模式，则返回 [PASTE]
function! HasPaste()
    if &paste
        return ' [PASTE] '
    endif
    return ''
endfunction
