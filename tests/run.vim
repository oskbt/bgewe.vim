" Differential test runner.
"
" Runs every case against one implementation and writes one line per case.
" tests/check.py runs it for the original script and for this plugin and compares the two outputs.
"
"   $BGEWE_IMPL   original | plugin
"   $BGEWE_OUT    output file
"   $BGEWE_ROOT   repository root
"   $BGEWE_REAL   1 = started with the user's own config (no -u NONE). Options are left as they are.

let s:real = ($BGEWE_REAL ==# '1')
if !s:real
  set nocompatible
  set encoding=utf-8
endif
scriptencoding utf-8
set nomore shortmess+=sIc noswapfile nohlsearch belloff=all
if !s:real
  set timeout timeoutlen=50
endif

let s:impl = $BGEWE_IMPL
let s:root = $BGEWE_ROOT
let s:out = []

" ---- option profiles -------------------------------------------------------
function! s:Profile(name) abort
  if s:real
    return
  endif
  set selection& whichwrap& ignorecase& smartcase& wrapscan& virtualedit& ambiwidth& selectmode& keymodel&
  if a:name ==# 'user'
    " the options of the author's own vimrc that can change a search or a cursor move
    set selection=exclusive whichwrap=b,s,[,],<,> ignorecase smartcase wrapscan virtualedit=block
    if !has('nvim') || exists('&ambiwidth') | set ambiwidth=double | endif
  elseif a:name ==# 'default'
    " Vim's defaults, except 'selection': the original set it to exclusive on every jump and the plugin
    " leaves it alone, so the two are compared with exclusive. tests/options.vim covers inclusive.
    set selection=exclusive
  elseif a:name ==# 'nowrapscan'
    set selection=exclusive nowrapscan
  elseif a:name ==# 'noic'
    set selection=exclusive noignorecase nosmartcase
  elseif a:name ==# 'select'
    set selection=exclusive selectmode=mouse,key keymodel=startsel,stopsel
  endif
endfunction

" ---- fixture ---------------------------------------------------------------
let s:fixture = [
      \ '<div class="box" id=''main''>Hello, World. これは テスト です。</div>',
      \ 'let x = foo(bar[1], {a: 2}) + "str" . ''q'';',
      \ '全角ＡＢＣ　と half 123 と ４５６、ｶﾀｶﾅ，end．',
      \ '',
      \ "  indented\ttab UPPER lower MiXed snake_case #$% (paren) [brk] {brc}",
      \ 'The quick brown fox. Jumps, over 42 lazy dogs! 3.14',
      \ '<a href="x"><b>bold</b></a> "a" ''b'' "" ''''',
      \ '  ',
      \ 'if (a[0] == b{1}) { return "x"; } // 終わり、です。',
      \ '末尾。',
      \ ]

" start positions: [line, character index (0-based)]
let s:starts = [[1, 0], [1, 19], [1, 40], [2, 14], [3, 6], [3, 20], [4, 0], [5, 12], [6, 24], [7, 11], [9, 9], [10, 2]]
let s:starts_few = [[1, 19], [3, 6], [6, 24], [10, 2]]

function! s:Reset() abort
  silent %delete _
  call setline(1, s:fixture)
  let @/ = 'o\w'
  let @z = ''
  let @" = 'UNNAMED'
endfunction

" ---- capture ---------------------------------------------------------------
let s:cap = {}
function! BgeweCapture() abort
  let l:m = mode(1)
  let l:c = getcurpos()
  let s:cap = {'mode': l:m, 'cur': l:c[1:4], 'v': getpos('v')[1:2], 'sel': '-'}
  if l:m =~# "^[vV\<C-v>sS\<C-s>]"
    if l:m =~# "^[sS\<C-s>]"
      execute "normal! \<C-g>"
    endif
    silent normal! "zy
    let s:cap.sel = @z
    let s:cap.vm = visualmode()
    let s:cap.lt = getpos("'<")[1:2]
    let s:cap.gt = getpos("'>")[1:2]
  endif
endfunction

function! s:Run(profile, name, lnum, cidx, pre, keys) abort
  call s:Reset()
  let l:line = getline(a:lnum)
  let l:col = (l:line ==# '') ? 1 : byteidx(l:line, a:cidx) + 1
  call cursor(a:lnum, l:col)
  let s:cap = {'mode': 'NOCAPTURE'}
  let v:errmsg = ''
  let l:tick = b:changedtick
  let l:hist = histnr(':')
  let l:jumps = len(getjumplist()[0])
  let l:sel0 = &selection
  " With a count of 1 in Normal mode the original searched from the start of the line (":.call search()").
  " The plugin searches from the cursor, so compare with what the original does without a count.
  let l:keys = (s:impl ==# 'original' && (a:pre ==# '' || a:pre =~# '\r$') && a:keys =~# '^1\D') ? a:keys[1:] : a:keys
  try
    call feedkeys(a:pre . l:keys . "\<F36>", 'tx')
  catch
    let s:cap.exception = v:exception
  endtry
  " leave whatever mode is left
  execute "normal! \<Esc>"
  if mode() !=# 'n'
    call feedkeys("\<C-\>\<C-n>", 'nx')
  endif
  let s:cap.selection = l:sel0 . '>' . &selection
  let s:cap.err = substitute(v:errmsg, '<SNR>\d\+_', '<SNR>_', 'g')
  let s:cap.changed = (b:changedtick != l:tick) ? join(getline(1, '$'), "\n") : 0
  let s:cap.hist = histnr(':') - l:hist
  let s:cap.jumps = len(getjumplist()[0]) - l:jumps
  let s:cap.search = @/
  let s:cap.unnamed = @"
  let l:id = printf('%s|%s|%d,%d|%s|%s', a:profile, a:name, a:lnum, a:cidx, strtrans(a:pre), strtrans(a:keys))
  call add(s:out, l:id . "\t" . s:Dump(s:cap))
endfunction

" stable text form of a dict (json_encode key order differs between Vim and Neovim)
function! s:Dump(d) abort
  let l:parts = []
  for l:k in sort(keys(a:d))
    call add(l:parts, l:k . '=' . strtrans(string(a:d[l:k])))
  endfor
  return join(l:parts, ' ; ')
endfunction

" ---- load the implementation ----------------------------------------------
if s:impl ==# 'original'
  execute 'source ' . fnameescape(s:root . '/tests/original/bgewe_key.vim')
else
  execute 'set runtimepath^=' . fnameescape(s:root)
  runtime plugin/bgewe.vim
endif

for s:mm in ['n', 'x', 's', 'o', 'i', 'c']
  execute s:mm . 'noremap <F36> <Cmd>call BgeweCapture()<CR>'
endfor

" ---- cases -----------------------------------------------------------------
let s:prefixes = ['b', 'ge', 'w', 'e']
let s:targets = ['w', '"', "'", 't', '[', ']', '{', '}', '(', ')', 's', '9', '0', ' ', '.', ',', 'a', 'e', 'j', 'u', 'l', 'k', 'h', 'z']

function! s:Matrix(profile, starts, pres, counts) abort
  call s:Profile(a:profile)
  for l:st in a:starts
    for l:p in s:prefixes
      for l:t in s:targets
        for l:pre in a:pres
          for l:n in a:counts
            call s:Run(a:profile, 'jump', l:st[0], l:st[1], l:pre, l:n . l:p . l:t)
          endfor
        endfor
      endfor
    endfor
  endfor
endfunction

enew!
call s:Reset()

" 1. every prefix x target, normal and the three Visual modes, with counts
call s:Matrix('user', s:starts, [''], ['', '1', '2', '3', '7'])
call s:Matrix('user', s:starts, ['v'], ['', '1', '2', '3'])
call s:Matrix('user', s:starts, ['vll', 'vhh', 'vj', 'vk'], ['', '2'])
call s:Matrix('user', s:starts, ['V', "\<C-v>", "\<C-v>jl"], ['', '2'])

" 2. other option profiles
for s:pf in s:real ? [] : ['default', 'nowrapscan', 'noic']
  call s:Matrix(s:pf, s:starts_few, ['', 'v', 'V', "\<C-v>"], ['', '1', '2', '3'])
endfor

" 3. the search register target with other patterns
call s:Profile('user')
for s:pat in ['\d', 'テスト', 'a\|b', '[', '\<\u', 'no such text', '']
  for s:st in s:starts_few
    for s:p in s:prefixes
      for s:pre in ['', 'v']
        for s:n in ['', '1', '3']
          call s:Reset()
          let s:keys = s:n . s:p . 's'
          " set the register after Reset() by typing it through the case itself
          let s:setreg = ":let @/ = " . string(s:pat) . "\<CR>"
          call s:Run('user', 'searchreg:' . s:pat, s:st[0], s:st[1], s:setreg . s:pre, s:keys)
        endfor
      endfor
    endfor
  endfor
endfor

" 4. the bare prefixes, the keys next to them, and operators
call s:Profile('user')
for s:st in s:starts
  for s:pre in ['', 'v', 'V']
    for s:k in ['b', 'ge', 'w', 'e', 'gg', 'G', 'gj', 'gk', 'gE', 'W', 'B', 'E', '3w', '2b', 'bx', 'w$', 'e5', 'ge=',
          \ 'ww', 'bw', 'ew', 'gew', '3ww', '2bw', '4ew', '2gew']
      call s:Run('user', 'bare', s:st[0], s:st[1], s:pre, s:k)
    endfor
  endfor
  for s:k in ['dw', 'de', 'db', 'dge', 'yw', 'ye', 'yb', 'dw"', 'ye''', 'dbt', 'd2w', 'cwX', 'ywP', 'dww', 'yww', 'dee', 'gUw', 'g~e', '>w', 'd3w)']
    call s:Run('user', 'operator', s:st[0], s:st[1], '', s:k)
  endfor
endfor

" Select mode is not compared: the original mapped it (:vnoremap), so that typing w, b, e or g
" over a selection did nothing. The plugin leaves Select mode alone; tests/options.vim checks that.

call writefile(s:out, $BGEWE_OUT)
qall!
