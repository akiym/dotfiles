set backspace=indent,eol,start
set history=100
let &directory = stdpath('cache') . '/tmp'
set updatetime=500
set nobackup
set hidden
set completeopt=menu

set ignorecase
set smartcase
set incsearch
set wrapscan

set autoindent
set expandtab
set shiftround
set shiftwidth=4
set tabstop=4

set number
set ruler
set showcmd
set laststatus=2
set statusline=%<%f\ %m%r%h%w%{'['.(&fenc!=''?&fenc:&enc).']['.&ff.']'}%=%l,%c%V%8P

"set ambw=double
set ambw=single
set encoding=utf-8
set fileencoding=utf-8
set fileencodings=utf-8,euc-jp,iso-2022-jp,utf-8,cp932
set fileformats=unix,dos,mac

"set clipboard+=unnamed
set clipboard=unnamedplus
set showmatch

set synmaxcol=300

"set completefunc=autoprogramming#complete

let g:python_host_prog = expand('~/.anyenv/envs/pyenv/versions/neovim2/bin/python')
let g:python3_host_prog = expand('~/.anyenv/envs/pyenv/versions/neovim3/bin/python')

syntax on

let s:dein_dir = stdpath('data') . '/dein'
let s:dein_repo_dir = s:dein_dir . '/repos/github.com/Shougo/dein.vim'

if &runtimepath !~# '/dein.vim'
  if !isdirectory(s:dein_repo_dir)
    execute '!git clone https://github.com/Shougo/dein.vim' s:dein_repo_dir
  endif
  let &runtimepath = s:dein_repo_dir . ',' . &runtimepath
endif

if dein#load_state(s:dein_dir)
  call dein#begin(s:dein_dir)
  call dein#load_toml(stdpath('config') . '/dein.toml', {'lazy': 0})
  call dein#load_toml(stdpath('config') . '/dein_lazy.toml', {'lazy': 1})
  call dein#end()
  call dein#save_state()
endif

filetype indent on
filetype plugin on


map p <Plug>(miniyank-autoput)
map P <Plug>(miniyank-autoPut)

" === color ===============================================================
set t_Co=256
set background=dark
colorscheme hybrid_reverse

set list
set listchars=tab:\ \ ,extends:»,trail:\ ,nbsp:%

highlight default TabSpace cterm=underline ctermfg=cyan
match TabSpace /\t/

let g:special_key_state = 1
function ToggleTab()
    if g:special_key_state
        highlight TabSpace none
        let g:special_key_state = 0
    else
        highlight TabSpace cterm=underline ctermfg=cyan
        let g:special_key_state = 1
    endif
endfunction
command ToggleTab :call ToggleTab()

" === tabs ================================================================
nnoremap <silent> tc :<C-u>tabnew<CR>:tabmove<CR>
nnoremap <silent> tn :<C-u>tabnext<CR>
nnoremap <silent> tp :<C-u>tabprevious<CR>
nnoremap <silent> th :<C-u>-tabmove<CR>
nnoremap <silent> tl :<C-u>+tabmove<CR>
nnoremap <silent> bn :<C-u>bnext<CR>
nnoremap <silent> bp :<C-u>bprevious<CR>
nnoremap <silent> bd :<C-u>bdelete<CR>
for n in range(1,9) | exe "nnoremap <silent> g".n." :buffer ".n."<cr>" | endfor

nmap sj <C-W>j
nmap sk <C-W>k
nmap sh <C-w>h
nmap sl <C-w>l

let mapleader = "\<Space>"

let g:lightline = {
      \ 'active': {
      \ 'left': [ [ 'mode', 'paste' ],
      \           [ 'filename', 'modified' ] ],
      \ 'right': [ [ 'lineinfo' ],
      \            [ 'percent' ],
      \            [ 'fugitive' ],
      \            [ 'fileformat', 'fileencoding', 'filetype' ] ],
      \ },
      \ 'component_function': {
      \   'readonly': 'LightlineReadonly',
      \   'modified': 'LightlineModified',
      \   'fugitive': 'LightlineFugitive',
      \   'filename': 'LightlineFilename'
      \ },
      \ 'component_expand': {
      \   'tabs': 'LightlineTabs',
      \ },
      \ 'separator': { 'left': '', 'right': '' },
      \ 'subseparator': { 'left': '', 'right': '' }
      \ }

function! LightlineModified()
  if &filetype == 'help'
    return ''
  elseif &modified
    return '+'
  elseif &modifiable
    return ''
  else
    return '-'
  endif
endfunction

function! LightlineReadonly()
  if &filetype == 'help'
    return ''
  elseif &readonly
    return 'x'
  else
    return ''
  endif
endfunction

function! LightlineFugitive()
  return exists('*fugitive#head') ? fugitive#head() : ''
endfunction

function! LightlineFilename()
  return ('' != LightlineReadonly() ? LightlineReadonly() . ' ' : '') .
       \ ('' != expand('%') ? expand('%') : '[No Name]')
endfunction

function! LightlineTabs()
  let [x, y, z] = [[], [], []]
  let nr = tabpagenr()
  let cnt = tabpagenr('$')
  for i in range(1, cnt)
    call add(i < nr ? x : i == nr ? y : z, '%'. i . 'T%{lightline#onetab(' . i . ',' . (i == nr) . ')}' . (i == cnt ? '%T' : ''))
  endfor
  let abbr = '...'
  let n = min([max([winwidth(0) / 18, 2]), 16])
  if len(x) > n && len(z) > n
    let x = extend(add(x[:n/2-1], abbr), x[-(n+1)/2:])
    let z = extend(add(z[:(n+1)/2-1], abbr), z[-n/2:])
  elseif len(x) + len(z) > 2 * n
    if len(x) > n
      let x = extend(add(x[:(2*n-len(z))/2-1], abbr), x[-(2*n-len(z)+1)/2:])
    elseif len(z) > n
      let z = extend(add(z[:(2*n-len(x)+1)/2-1], abbr), z[-(2*n-len(x))/2:])
    endif
  endif
  return [x, y, z]
endfunction

let g:lightline.tab = {
      \ 'active': [ 'filename', 'modified' ],
      \ 'inactive': [ 'filename', 'modified' ]
      \ }

let g:lightline.tab_component_function = {
      \ 'filename': 'LightlineTabFilename',
      \ 'modified': 'lightline#tab#modified',
      \ 'readonly': 'lightline#tab#readonly',
      \ 'tabnum': 'lightline#tab#tabnum' }

function! LightlineTabFilename(n) abort
  let buflist = tabpagebuflist(a:n)
  let winnr = tabpagewinnr(a:n)
  let filename = expand('#'.buflist[winnr - 1].':p:.')
  let _ = pathshorten(filename)
  return _ !=# '' ? _ : '[No Name]'
endfunction

" === unite ===============================================================
let g:unite_enable_start_insert = 1
let g:unite_enable_smart_case = 1
let g:unite_source_grep_command = 'pt'
let g:unite_source_grep_default_opts = '--nogroup --nocolor --column'
let g:unite_source_grep_recursive_opt = ''
let g:unite_source_tag_max_fname_length = 50
let s:file_rec_ignore_pattern = '\%(^\|/\)\%(local\|node_modules\|cover_db\|blib\|tmp\)/'
call unite#filters#matcher_default#use(['matcher_fuzzy'])
call unite#filters#sorter_default#use(['sorter_rank'])
call unite#custom#source('file', 'ignore_pattern', s:file_rec_ignore_pattern)
call unite#custom#source('file_rec', 'ignore_pattern', s:file_rec_ignore_pattern)
call unite#custom#source('file_rec/async', 'ignore_pattern', s:file_rec_ignore_pattern)
call unite#custom#source('grep', 'ignore_pattern', s:file_rec_ignore_pattern)

call unite#custom#default_action('file', 'tabopen')
call unite#custom#default_action('file_rec/async', 'tabopen')

nmap bg :Unite -buffer-name=files tab file_rec/async file/new<CR>
nmap bo :Unite outline<CR>
nmap bf :Unite grep:. -buffer-name=search-buffer -default-action=tabopen<CR>
nmap bc :<C-u>UniteWithCursorWord -buffer-name=files tab file_rec/async<CR>
nmap bt :Unite -buffer-name=tags tag<CR>
nmap bv :Unite -buffer-name=tags tag -default-action=tabopen<CR>
nmap br :UniteWithCursorWord -default-action=right tag<CR>
nmap bb :<C-u>UniteWithCursorWord grep:. -buffer-name=search-buffer -default-action=tabopen<CR>

autocmd BufEnter *
\   if empty(&buftype)
\|      nnoremap <buffer> <C-]> :<C-u>UniteWithCursorWord tag<CR>
\|      nnoremap <buffer> <C-\> :<C-u>UniteWithCursorWord -default-action=tabopen tag<CR>
\|      nnoremap <buffer> <C-j> :<C-u>Unite jump<CR>
\|  endif

" === neocomplcache =======================================================
"let g:neocomplcache_enable_at_startup = 1
"let g:neocomplcache_enable_smart_case = 1
"let g:neocomplcache_enable_camel_case_completion = 1
"let g:neocomplcache_enable_underbar_completion = 1
"let g:neocomplcache_min_syntax_length = 2
"let g:neocomplcache_lock_buffer_name_pattern = '\*ku\*'
"
"let g:neocomplcache_enable_fuzzy_completion=1
"let g:neocomplache_fuzzy_completion_start_length=2
"
"let g:neocomplcache_dictionary_filetype_lists = {
"    \ 'default' : '',
"    \ 'perl' : '~/.vim/completions/perl',
"    \ 'xs' : '~/.vim/completions/xs',
"    \ }
"let g:neocomplcache_ctags_arguments_list = {
"    \ 'perl' : '-R -h ".pm"'
"    \ }
"let g:neocomplcache_include_patterns = {
"  \ 'perl' : '^\s*use',
"  \ }
"
"if !exists('g:neocomplcache_keyword_patterns')
"    let g:neocomplcache_keyword_patterns = {}
"endif
"let g:neocomplcache_keyword_patterns['default'] = '\h\w*'
"autocmd FileType perl6 let g:neocomplcache_keyword_patterns['default'] = '\h[\w-]*'

" if !exists('g:neocomplcache_force_omni_patterns')
"     let g:neocomplcache_force_omni_patterns = {}
" endif
" let g:neocomplcache_force_omni_patterns.perl = '\h\w*->\h\w*\|\h\w*::'
" " let g:neocomplcache_force_omni_patterns.perl = '\h\w*->\h\w*'

"if !exists('g:neocomplcache_delimiter_patterns')
"    let g:neocomplcache_delimiter_patterns = {}
"endif
"let g:neocomplcache_delimiter_patterns.perl = ['::']

"if !exists('g:neocomplcache_filename_include_exprs')
"    let g:neocomplcache_filename_include_exprs = {}
"endif
"let g:neocomplcache_filename_include_exprs.perl = 'fnamemofidy(substitute(v:fname, "/", "::", "g"), ":r")'

let g:neosnippet#enable_snipmate_compatibility = 1
let g:neosnippet#snippets_directory = stdpath('config') . '/snippets'

imap <C-k> <Plug>(neosnippet_expand_or_jump)
smap <C-k> <Plug>(neosnippet_expand_or_jump)
inoremap <expr><C-g> neocomplcache#undo_completion()
inoremap <expr><C-l> neocomplcache#complete_common_string()

imap <expr><TAB> neocomplcache#plugin#snippets_complete#expandable() ? "\<Plug>(neocomplcache_snippets_expand)" : "\<TAB>"
smap <TAB> <Plug>(neocomplcache_snippets_expand)

inoremap <expr><CR>  neocomplcache#smart_close_popup() . "\<CR>"
inoremap <expr><TAB> pumvisible() ? "\<C-n>" : "\<TAB>"
inoremap <expr><C-h> neocomplcache#smart_close_popup()."\<C-h>"
inoremap <expr><BS>  neocomplcache#smart_close_popup()."\<C-h>"
inoremap <expr><C-y> neocomplcache#close_popup()
inoremap <expr><C-e> neocomplcache#cancel_popup()

autocmd FileType css           setlocal omnifunc=csscomplete#CompleteCSS
autocmd FileType html,markdown setlocal omnifunc=htmlcomplete#CompleteTags
autocmd FileType javascript    setlocal omnifunc=javascriptcomplete#CompleteJS
"autocmd FileType python        setlocal omnifunc=pythoncomplete#Complete
autocmd FileType xml           setlocal omnifunc=xmlcomplete#CompleteTags

" === tagbar ==============================================================
let g:tagbar_iconchars = ['>', 'v']
nmap <F8> :TagbarToggle<CR>

" === quickrun ============================================================

augroup quickrun
    autocmd!
    autocmd FileType quickrun AnsiEsc
augroup END

let g:quickrun_config = {'*': {'split': ''}}
let g:quickrun_config._ = {
    \ 'runner': 'vimproc',
    \ 'runner/vimproc/updatetime': 10,
    \ 'outputter/buffer/close_on_empty': 1,
    \ }

" === easymotion ==========================================================
"let g:EasyMotion_do_mapping = 0
"
"nmap s <Plug>(easymotion-s2)
"map f <Plug>(easymotion-bd-fl2)
"noremap W b

" === python ==============================================================

" === golang ==============================================================
au BufRead,BufNewFile *.go setf go
let g:go_fmt_autosave = 1
let g:go_fmt_fail_silently = 0
let g:go_fmt_command = "goimports"
let g:go_snippet_engine = "neosnippet"
let g:gocomplete#system_function = 'vimproc#system'

au FileType go nmap <Leader>s <Plug>(go-implements)
au FileType go nmap <Leader>i <Plug>(go-info)
au FileType go nmap <Leader>gd <Plug>(go-doc)
au FileType go nmap <Leader>gv <Plug>(go-doc-vertical)
au FileType go nmap <Leader>gb <Plug>(go-doc-browser)
au FileType go nmap <leader>r <Plug>(go-run)
au FileType go nmap <leader>b <Plug>(go-build)
au FileType go nmap <leader>t <Plug>(go-test)
au FileType go nmap <leader>c <Plug>(go-coverage)
au FileType go nmap <Leader>ds <Plug>(go-def-split)
au FileType go nmap <Leader>dv <Plug>(go-def-vertical)
au FileType go nmap <Leader>dt <Plug>(go-def-tab)
au FileType go nmap <Leader>e <Plug>(go-rename)

let g:go_highlight_functions = 1
let g:go_highlight_methods = 1
let g:go_highlight_structs = 1
let g:go_highlight_interfaces = 1

autocmd FileType go :highlight goErr cterm=bold ctermfg=214
autocmd FileType go :match goErr /\<err\>/

autocmd FileType go highlight SpecialKey cterm=none ctermfg=none

" rust
let g:racer_cmd = expand('~/.cargo/bin/racer')
let g:racer_experimental_completer = 1

" === misc ================================================================
noremap <C-p> <C-o>
noremap <C-n> <C-i>

inoremap <BS> <Del>
inoremap <C-f> <C-x><C-o>

inoremap <C-j> ::

vnoremap <silent> <Enter> :EasyAlign<cr>

vmap s !sort<CR>
vmap t :EasyAlign =<CR>
vmap w :s/\(..\)/\\x\1/g<CR>
vmap <Leader>c <Plug>(caw:zeropos:toggle)

nnoremap <S-Tab> <<
inoremap <S-Tab> <C-d>

augroup fileindent
    autocmd FileType coffee setlocal sw=2 sts=2 ts=2 et
    "autocmd FileType javascript setlocal sw=4 sts=4 ts=4 et
    autocmd FileType javascript setlocal sw=2 sts=2 ts=2 et
    autocmd FileType go setlocal sw=4 ts=4 sts=4 noet
    autocmd BufNewFile,BufRead *.html setlocal tabstop=2 shiftwidth=2
augroup END

augroup filetypedetect
    autocmd! BufNewFile,BufRead *.md setf markdown
augroup END

autocmd FileType * setlocal formatoptions-=ro
autocmd BufRead,BufNewFile Makefile set noexpandtab

let g:autoswap_detect_tmux = 1

augroup vimrc-auto-mkdir
    autocmd!
    autocmd BufWritePre * call s:auto_mkdir(expand('<afile>:p:h'))
    function! s:auto_mkdir(dir)
    if !isdirectory(a:dir)
        call mkdir(iconv(a:dir, &encoding, &termencoding), 'p')
    endif
    endfunction
augroup END

function! s:exploit_py_template()
    call append(0, "# -*- coding: utf-8 -*-")
    call cursor(2, 0)
endfunction
autocmd BufNewFile *.py call s:exploit_py_template()

function! s:exploit_sh_template()
    call append(0, "#!/bin/bash")
    call cursor(2, 0)
endfunction
autocmd BufNewFile *.sh call s:exploit_sh_template()
