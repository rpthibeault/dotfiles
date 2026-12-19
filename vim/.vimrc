set nocompatible
if has("win16") || has("win32") || has("win64")
  set noshelltemp " annoying Powershell errors
endif

if (has("nvim"))
  "For Neovim 0.1.3 and 0.1.4 < https://github.com/neovim/neovim/pull/2198 >
  let $NVIM_TUI_ENABLE_TRUE_COLOR=1
endif
"For Neovim > 0.1.5 and Vim > patch 7.4.1799 < https://github.com/vim/vim/commit/61be73bb0f965a895bfb064ea3e55476ac175162 >
"Based on Vim patch 7.4.1770 (`guicolors` option) < https://github.com/vim/vim/commit/8a633e3427b47286869aa4b96f2bfc1fe65b25cd >
" < https://github.com/neovim/neovim/wiki/Following-HEAD#20160511 >
if (has("termguicolors"))
  if !empty($TMUX)
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif
" Allow color schemes to do bright colors without forcing bold.
if &t_Co == 8 && $TERM !~# '^Eterm'
  set t_Co=16
endif
set t_ut=

syntax on
colorscheme onedark
set background=dark

set complete-=i " don't scan included files, tags file is more performant
set nrformats-=octal " disable octal format for number processing.

set autoindent
set smartindent
set wrap

set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2
set smarttab

set number
set relativenumber
set ignorecase
set smartcase
set hlsearch
set incsearch
set lazyredraw             " Don't redraw screen during macros
set ttyfast                " Improves redrawing for newer computers
set magic
set showmatch
set mat=2

set belloff=all

set tm=500
set regexpengine=0
set encoding=utf8
set showbreak=↪︎

set autoread
" Increase history size to 1000 items.
if &history < 1000
  set history=1000
endif
" Allow for up to 50 opened tabs on Vim start.
if &tabpagemax < 50
  set tabpagemax=50
endif
" Always save upper case variables to viminfo file.
if !empty(&viminfo)
  set viminfo^=!
endif
" Don't save options in sessions and views
set sessionoptions-=options
set viewoptions-=options

" Load matchit.vim, but only if the user hasn't installed a newer version.
if !exists('g:loaded_matchit') && findfile('plugin/matchit.vim', &rtp) ==# ''
  runtime! macros/matchit.vim
endif

" Hide buffers instead of asking if to save them.
set hidden
set title " set window title by default
" Always focus on splited window.
set splitright
set splitbelow


" Ignore compiled files
set wildignore=*.o,*~,*.pyc
if has("win16") || has("win32") || has("win64")
    set wildignore+=.git\*,.hg\*,.svn\*
else
    set wildignore+=*/.git/*,*/.hg/*,*/.svn/*,*/.DS_Store
endif

set backspace=eol,start,indent
set whichwrap+=<,>,h,l

if has("gui_running")
    set guioptions-=T
    set guicursor=a:blinkon0
    set guioptions-=r 
    set guioptions-=L 
    set guioptions-=b 
endif

" Turn backup off, since most stuff is in git etc. anyway...
set nobackup
set nowb
set noswapfile
" Disable writebackup because some tools have issues with it:
" https://github.com/neoclide/coc.nvim/issues/649
set nowritebackup
" Auto reload if file was changed somewhere else (for autoread)
au FocusGained,BufEnter,CursorHold,CursorHoldI * if !bufexists("[Command Line]") | checktime | endif

set colorcolumn=100

" Return to last edit position when opening files
au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

" ----- Plugin stuff:
set wildignore+=*\\tmp\\*,*.swp,*.zip,*.exe  " Windows
" vim airline
let g:airline_theme='onedark'
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#ale#enabled = 1 " integrate with ale
" Customize statusline with fugitive (thanks to telemachus)
set ls=2
set statusline=%<%f\ %h%m%r%y
            \%{exists('g:loaded_fugitive')?fugitive#statusline():''}
            \%=%-14.(%l,%c%V%)\ %P

" Ctags (*before fzf)
"set tags=./tags;,tags;
" Search upwards for tags file instead only locally
if has('path_extra')
  setglobal tags-=./tags tags-=./tags; tags^=./tags;
endif

" fzf
" enable it inside vim by adding the install dir to &runtimepath 
if has('win16') || has('win32') || has('win64')
  set rtp+=C:/Users/rthibeault/fzf
else
  set rtp+=~/.fzf
endif
let g:fzf_vim = {}
let g:fzf_vim.preview_window = ['right,50%', 'ctrl-/']
let g:fzf_tags_command = 'cut -f1,2 tags'
let g:fzf_vim.buffers_jump = 1 

" better tag navigation UX
set showcmd
set wildmenu

" context.vim

" vim fugitive

" -------------------------------------------------------------------------------------------------
"                                           Functions
" -------------------------------------------------------------------------------------------------

" Delete trailing white space on save
function! CleanExtraSpaces()
    let save_cursor = getpos(".")
    let old_query = getreg('/')
    let old_query_type = getregtype('/')
    silent! %s/\s\+$//e
    call setpos('.', save_cursor)
    call setreg('/', old_query, old_query_type)
endfunction

" function! GetGitRoot(dir)
"   if empty(a:dir) && exists('*FugitiveWorkTree')
"     let root = FugitiveWorkTree()
"     if !empty(root)
"       return root
"     endif
"   endif
"   let dir = len(a:dir) ? a:dir : substitute(split(expand('%:p:h'), '[/\\]\.git\([/\\]\|$\)')[0], '^fugitive://', '', '')
"   silent let root = systemlist('git -C ' . shellescape(dir) . ' rev-parse --show-toplevel')[0]
"   return v:shell_error ? '' : (len(a:dir) ? fnamemodify(a:dir, ':p') : root)
" endfunction

function! GetGitRoot(dir)
  if empty(a:dir) && exists('*FugitiveWorkTree')
    let root = FugitiveWorkTree()
    if !empty(root)
      return root
    endif
  endif

  let dir = !empty(a:dir) ? a:dir : expand('%:p:h')
  if empty(dir)
    return ''
  endif

  let dir = substitute(dir, '^fugitive://', '', '')
  
  if has('win16') || has('win32') || has('win64')
    let dir = split(dir, '[/\\]\.git\([/\\]\|$\)')[0]
    let dir = fnamemodify(resolve(dir), ':p')
    let cmd = 'git -C ' . shellescape(dir) . ' rev-parse --show-toplevel'
  else
    let dir = split(dir, '/\.git\(/\|$\)')[0]
    let dir = fnamemodify(resolve(dir), ':p')
    let cmd = 'git -C ' . shellescape(dir) . ' rev-parse --show-toplevel 2>/dev/null'
  endif

  let out = systemlist(cmd)
    if v:shell_error || empty(out)
    return ''
  endif

  return out[0]
endfunction

" -------------------------------------------------------------------------------------------------
"                                  Ctags global highlighting
" -------------------------------------------------------------------------------------------------

let s:ctags_variables_cache = {}

function! SetGlobalVariableHighlight()
  " Solarized magenta.
  highlight CGlobalVariable guifg=#d33682 ctermfg=125
endfunction

function! GetCtagsVariables(tagsfile)
  let l:tagsfile = fnamemodify(a:tagsfile, ':p')
  let l:mtime = getftime(l:tagsfile)
  let l:cache_key = l:tagsfile . ':' . l:mtime

  if has_key(s:ctags_variables_cache, l:cache_key)
    return s:ctags_variables_cache[l:cache_key]
  endif

  " Discard cached data for older versions of this tags file.
  for l:key in keys(s:ctags_variables_cache)
    if stridx(l:key, l:tagsfile . ':') == 0
      call remove(s:ctags_variables_cache, l:key)
    endif
  endfor

  let l:variables = {}

  for l:line in readfile(l:tagsfile)
    " Ignore ctags metadata lines.
    if l:line =~# '^!'
      continue
    endif

    let l:fields = split(l:line, "\t", 1)

    " Expected layout:
    " name  file  ex-command  kind  optional-fields...
    if len(l:fields) < 4 || l:fields[3] !=# 'v'
      continue
    endif

    let l:name = l:fields[0]

    " C identifiers are safe for :syntax keyword. This also prevents
    " malformed or language-specific tag names from becoming commands.
    if l:name =~# '^[A-Za-z_][A-Za-z0-9_]*$'
      let l:variables[l:name] = 1
    endif
  endfor

  let l:names = sort(keys(l:variables))
  let s:ctags_variables_cache[l:cache_key] = l:names

  return l:names
endfunction

function! HighlightCtagsVariables()
  " tagfiles() respects the current buffer and your 'tags' setting.
  let l:tagfiles = filter(tagfiles(), 'filereadable(v:val)')

  silent! syntax clear CGlobalVariable
  unlet! b:ctags_variable_highlight_key

  if empty(l:tagfiles)
    return
  endif

  " Your setup normally resolves to one project tags file.
  let l:tagsfile = fnamemodify(l:tagfiles[0], ':p')
  let l:key = l:tagsfile . ':' . getftime(l:tagsfile)

  " Avoid reapplying thousands of syntax keywords on every BufEnter.
  if get(b:, 'ctags_variable_highlight_key', '') ==# l:key
    return
  endif

  let l:variables = GetCtagsVariables(l:tagsfile)

  " Use chunks to avoid exceeding Vim's command-length limit.
  let l:chunk_size = 200

  for l:start in range(0, len(l:variables) - 1, l:chunk_size)
    let l:chunk = l:variables[
          \ l:start :
          \ min([l:start + l:chunk_size - 1, len(l:variables) - 1])
          \ ]

    execute 'syntax keyword CGlobalVariable ' . join(l:chunk)
  endfor

  let b:ctags_variable_highlight_key = l:key
endfunction

call SetGlobalVariableHighlight()

augroup CtagsVariableHighlight
  autocmd!

  " Apply when a C buffer gets its filetype.
  autocmd FileType c,cpp call HighlightCtagsVariables()

  " Detect a regenerated tags file when returning to a buffer.
  autocmd BufEnter *.c,*.h,*.cc,*.cpp,*.cxx,*.hpp
        \ call HighlightCtagsVariables()

  " Reapply after changing colour schemes.
  autocmd ColorScheme * call SetGlobalVariableHighlight()
augroup END

let s:ctags_job = v:null

function! CtagsFinished(channel)
  if &filetype ==# 'c' || &filetype ==# 'cpp'
    unlet! b:ctags_variable_highlight_key
    call HighlightCtagsVariables()
  endif
endfunction

function! UpdateCtags()
  " Don't start another ctags instance if one is already running.
  if s:ctags_job isnot v:null
    let l:status = job_status(s:ctags_job)

    if l:status ==# 'run'
      return
    endif
  endif

  let l:root = GetGitRoot('')
  if empty(l:root)
    return
  endif

  let s:ctags_job = job_start(
        \ ['ctags', '-R'],
        \ {
        \   'cwd': l:root,
        \   'out_io': 'null',
        \   'err_io': 'null',
        \   'close_cb': function('CtagsFinished'),
        \ }
        \ )
endfunction

augroup CtagsAutoUpdate
  autocmd!
  autocmd BufWritePost *.c,*.h call UpdateCtags()
augroup END

" -------------------------------------------------------------------------------------------------
"                                     Keybinds and Mappings
" -------------------------------------------------------------------------------------------------

" ----- Keybinds and mappings
let mapleader = " "

" Moving between splits
nnoremap <C-j> <C-W>j
nnoremap <C-k> <C-W>k
nnoremap <C-h> <C-W>h
nnoremap <C-l> <C-W>l

" Don't use tabs, use splits preferably
map <C-Right> :tabnext<CR>
map <C-Left> :tabprev<CR>

noremap <Up> <Nop>
noremap <Down> <Nop>
noremap <Left> <Nop>
noremap <Right> <Nop>

" Auto center stuff
noremap n nzz
noremap N Nzz

noremap <C-u> <C-u>zz
noremap <C-d> <C-d>zz

" -- Clear highlights on search when pressing <Esc> in normal mode
nnoremap <Esc> :nohlsearch<CR>

" [s]earch [files]
nnoremap <leader>sf :Files<CR>
" [s]earch in current open buffer [/]
nnoremap <leader>s/ :BLines<CR>
" [s]earch [s]tring in current open buffer
nnoremap <leader>ss :BLines <C-r><C-w><CR>
" [s]earch [t]ags
nnoremap <leader>st :Tags<CR> 

" [g]o [r]eferences (under cursor)
nnoremap <leader>gr :Ag <C-r><C-w><CR>
" [g]o [d]efinition (under cursor)
nnoremap <leader>gd :Tags <C-r><C-w><CR>
" [g]o [D]declaration (under cursor)
nnoremap <leader>gD :tselect <C-r><C-w><CR>


" classic jump to definition - no UI
nnoremap <leader>j <C-]>
" jump back from definition
nnoremap <leader>k <C-t>

