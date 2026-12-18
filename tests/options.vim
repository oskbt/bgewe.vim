" Tests for the options, which the original script did not have.
" Each case sets options, loads the plugin fresh, types keys and compares with an expected value.
"
"   nvim --headless -u NONE -i NONE -n -S tests/options.vim
"   $BGEWE_ROOT   repository root      $BGEWE_OUT   result file

set nocompatible
set encoding=utf-8
scriptencoding utf-8
set nomore shortmess+=sIc noswapfile belloff=all timeout timeoutlen=50
execute 'set runtimepath^=' . fnameescape($BGEWE_ROOT)

let s:text = [
      \ 'say "hello" and (go) to [x] {y} now',
      \ 'abc 123 def 4567 全角ＡＢ half、end。 <b>tag</b>',
      \ "it's a 'quote' line",
      \ ]
let s:results = []
let s:failed = 0

function! s:Load(options) abort
  mapclear | mapclear! | nmapclear | xmapclear | smapclear | omapclear
  for l:name in ['operator', 'prefixes', 'targets', 'disable_bare', 'original_key', 'no_default_mappings']
    execute 'unlet! g:bgewe_' . l:name
  endfor
  for [l:k, l:v] in items(a:options)
    let g:['bgewe_' . l:k] = l:v
  endfor
  unlet! g:loaded_bgewe
  runtime plugin/bgewe.vim
  for l:m in ['n', 'x', 's', 'o']
    execute l:m . 'noremap <F36> <Cmd>call BgeweState()<CR>'
  endfor
endfunction

let s:state = {}
function! BgeweState() abort
  let s:state = {'mode': mode(), 'pos': [line('.'), charcol('.')]}
endfunction

" type keys at [line, character column]; return what Check() compares
function! s:Type(pos, keys) abort
  silent %delete _
  call setline(1, s:text)
  call setcursorcharpos(a:pos[0], a:pos[1])
  let @z = ''
  let s:state = {}
  try
    call feedkeys(a:keys . "\<F36>", 'tx')
  catch
    let s:state.error = v:exception
  endtry
  let l:mode = get(s:state, 'mode', mode())
  if l:mode =~# "^[vV\<C-v>]"
    silent normal! "zy
    let s:state.selected = @z
  else
    execute "normal! \<Esc>"
  endif
  let s:state.line = getline(a:pos[0])
  let s:state.reg = @z
  return s:state
endfunction

function! s:Check(name, got, want) abort
  let l:ok = (type(a:got) == type(a:want)) && (a:got ==# a:want)
  if !l:ok | let s:failed += 1 | endif
  call add(s:results, (l:ok ? 'ok   ' : 'FAIL ') . a:name . (l:ok ? '' : '   got ' . string(a:got) . '   want ' . string(a:want)))
endfunction

enew!

" ---- 'selection' is left alone ---------------------------------------------
call s:Load({})
set selection=inclusive
call s:Check('a jump leaves selection alone', [s:Type([1, 1], 'w"').pos, &selection], [[1, 5], 'inclusive'])
call s:Check('count 2', s:Type([1, 1], '2w"').pos, [1, 11])
call s:Check('Visual mode is mapped', maparg('w"', 'x') !=# '', 1)
call s:Check('inclusive: v w" selects up to the quote', s:Type([1, 1], 'vw"').selected, 'say ')
call s:Check('inclusive: v e9 selects through the number', s:Type([2, 1], 've9').selected, 'abc 123')
call s:Check('inclusive: v w9 stops before the number', s:Type([2, 1], 'vw9').selected, 'abc ')
call s:Check('inclusive: v w( stops before the paren', s:Type([1, 1], 'vw(').selected, 'say "hello" and ')
set selection=exclusive
call s:Check('exclusive: v w" selects up to the quote', s:Type([1, 1], 'vw"').selected, 'say ')
call s:Check('exclusive: v e9 selects through the number', s:Type([2, 1], 've9').selected, 'abc 123')
call s:Check('exclusive: v w9 stops before the number', s:Type([2, 1], 'vw9').selected, 'abc ')
call s:Check('exclusive: v b" from the middle', s:Type([1, 9], 'vb"').selected, 'hel')
call s:Check('exclusive: v ge9 backward to a number end', s:Type([2, 10], 'vge9').pos, [2, 8])
set selection=inclusive

call s:Check('inclusive: v b" stops just after the quote', s:Type([1, 9], 'vb"').selected, 'hell')
call s:Check('inclusive: v b) lands on the paren', s:Type([1, 23], 'vb)').selected, ') to')
call s:Check('inclusive: v ge9 backward to a number end', s:Type([2, 10], 'vge9').selected, '3 de')
call s:Check('inclusive: v b9 backward to a number start', s:Type([2, 10], 'vb9').selected, '123 de')
call s:Check('inclusive: V w" stays linewise', s:Type([1, 1], 'Vw"').selected, s:text[0] . "\n")
for s:value in ['inclusive', 'exclusive', 'old']
  let &selection = s:value
  call s:Type([1, 1], 'w"')
  call s:Type([1, 1], 'vej')
  call s:Type([1, 9], 'vb"')
  call s:Check('a jump leaves selection=' . s:value, &selection, s:value)
endfor
set selection=inclusive

" ---- defaults --------------------------------------------------------------
call s:Load({})
set selection=inclusive
call s:Check('default: Visual mode is mapped', maparg('w"', 'x') !=# '', 1)
for s:key in ['w"', 'w', 'b', 'e', 'ge', 'ww', 'bj']
  call s:Check('default: Select mode is not mapped: ' . s:key, maparg(s:key, 's'), '')
endfor
for s:key in ['w', 'b', 'e', 'g']
  call s:Check('default: typing ' . s:key . ' over a selection replaces it', s:Type([1, 1], "v\<C-g>" . s:key . "\<Esc>").line, s:key . 'ay "hello" and (go) to [x] {y} now')
endfor
call s:Check('default: typing w" over a selection replaces it', s:Type([1, 1], "v\<C-g>w\"\<Esc>").line, 'w"ay "hello" and (go) to [x] {y} now')
call s:Check('default: count 1 searches from the cursor', s:Type([1, 6], '1w"').pos, [1, 11])
call s:Check('default: count 1 backward searches from the cursor', s:Type([1, 9], '1b"').pos, [1, 5])
call s:Check('default: count 1 is the same as no count', s:Type([2, 6], '1ej').pos, s:Type([2, 6], 'ej').pos)
call s:Check('default: operator-pending is not mapped', maparg('w"', 'o'), '')
call s:Check('default: dw is the plain dw', s:Type([1, 1], 'dw').line, '"hello" and (go) to [x] {y} now')
call s:Check('default: bare w does nothing', s:Type([1, 1], 'w').pos, [1, 1])
call s:Check('default: ww is w', s:Type([1, 1], 'ww').pos, [1, 5])
call s:Check('default: 3ww is 3w', s:Type([1, 1], '3ww').pos, [1, 11])
call s:Check('default: bw is b', s:Type([1, 13], 'bw').pos, [1, 11])
call s:Check('default: ew is e', s:Type([1, 1], 'ew').pos, [1, 3])
call s:Check('default: gew is ge', s:Type([1, 13], 'gew').pos, [1, 11])

" ---- every default target once, forward from the start of its line ---------
set selection=exclusive
let s:forward = [
      \ ['"', 1, [1, 5]], ["'", 3, [3, 3]], ['(', 1, [1, 17]], [')', 1, [1, 20]], ['[', 1, [1, 25]], [']', 1, [1, 27]],
      \ ['{', 1, [1, 29]], ['}', 1, [1, 31]], ['t', 2, [2, 33]], ['9', 2, [2, 5]], ['0', 2, [2, 5]], [' ', 2, [2, 4]],
      \ ['.', 2, [2, 31]], [',', 2, [2, 27]], ['a', 2, [2, 9]], ['j', 2, [2, 18]], ['z', 2, [2, 18]], ['h', 2, [2, 22]],
      \ ['l', 1, [1, 6]], ['k', 1, [1, 5]],
      \ ]
for [s:key, s:lnum, s:want] in s:forward
  call s:Check('target w' . s:key, s:Type([s:lnum, 1], 'w' . s:key).pos, s:want)
endfor
set noignorecase
call s:Check('target wu without ignorecase', s:Type([3, 1], 'wu').pos, [2, 20])
set ignorecase&
let @/ = 'def'
call s:Check('target ws uses the search register', s:Type([2, 1], 'ws').pos, [2, 9])
call s:Check('target es lands on the end of the match', s:Type([2, 1], 'es').pos, [2, 11])
let @/ = "'quote'"
call s:Check('target ws with a quote in the search register', s:Type([3, 1], 'ws').pos, [3, 8])
let @/ = 'a|b'''
call s:Check('target ws with a bar and a quote does not raise', has_key(s:Type([3, 1], 'ws'), 'error'), 0)

" ---- backward --------------------------------------------------------------
call s:Check('b" backward', s:Type([1, 9], 'b"').pos, [1, 5])
call s:Check('ge9 lands on the last digit', s:Type([2, 10], 'ge9').pos, [2, 7])
call s:Check('b9 lands on the first digit', s:Type([2, 10], 'b9').pos, [2, 5])
call s:Check('e9 lands on the last digit', s:Type([2, 1], 'e9').pos, [2, 7])
call s:Check('ej lands on the last full-width character', s:Type([2, 1], 'ej').pos, [2, 21])
call s:Check('bj backward to a full-width character', s:Type([2, 30], 'bj').pos, [2, 27])
call s:Check('3w9 wraps around after the last number', s:Type([1, 1], '3w9').pos, [2, 5])
call s:Check('2w9 second number', s:Type([2, 1], '2w9').pos, [2, 13])

" ---- operator = 1 ----------------------------------------------------------
call s:Load({'operator': 1})
for s:selection in ['inclusive', 'exclusive']
  let &selection = s:selection
  call s:Check('operator (' . s:selection . '): dw" deletes up to the quote', s:Type([1, 1], 'dw"').line, '"hello" and (go) to [x] {y} now')
  call s:Check('operator (' . s:selection . '): de9 deletes through the number', s:Type([2, 1], 'de9').line, ' def 4567 全角ＡＢ half、end。 <b>tag</b>')
  call s:Check('operator (' . s:selection . '): dw9 deletes up to the number', s:Type([2, 1], 'dw9').line, '123 def 4567 全角ＡＢ half、end。 <b>tag</b>')
  call s:Check('operator (' . s:selection . '): "zyw( yanks up to the paren', s:Type([1, 1], '"zyw(').reg, 'say "hello" and ')
  call s:Check('operator (' . s:selection . '): "zyej yanks through the full-width run', s:Type([2, 14], '"zyej').reg, '567 全角ＡＢ')
  call s:Check('operator (' . s:selection . '): db" deletes back to just after the quote', s:Type([1, 9], 'db"').line, 'say "lo" and (go) to [x] {y} now')
  call s:Check('operator (' . s:selection . '): d2w" uses the count', s:Type([1, 1], 'd2w"').line, '" and (go) to [x] {y} now')
  call s:Check('operator (' . s:selection . '): dww is dw', s:Type([1, 1], 'dww').line, '"hello" and (go) to [x] {y} now')
  call s:Check('operator (' . s:selection . '): dge9 deletes back through the number end', s:Type([2, 10], 'dge9').line, 'abc 12f 4567 全角ＡＢ half、end。 <b>tag</b>')
  call s:Check('operator (' . s:selection . '): cw"X changes up to the quote', s:Type([1, 1], "cw\"X\<Esc>").line, 'X"hello" and (go) to [x] {y} now')
  call s:Check('operator (' . s:selection . '): normal mode still jumps', s:Type([1, 1], 'w"').pos, [1, 5])
endfor

" ---- custom targets and prefixes -------------------------------------------
call s:Load({'targets': {'x': 'x\+', 'q': {'pattern': 'and', 'kind': 'run'}, 'j': '', 'p': {'pattern': '(', 'kind': 'open'}}})
call s:Check('custom: string target', s:Type([1, 1], 'wx').pos, [1, 26])
call s:Check('custom: dict target', s:Type([1, 1], 'wq').pos, [1, 13])
call s:Check('custom: dict target with e', s:Type([1, 1], 'eq').pos, [1, 15])
call s:Check('custom: open kind', s:Type([1, 30], 'bp').pos, [1, 17])
call s:Check('custom: empty string removes a default', maparg('wj', 'n'), '')
call s:Check('custom: other defaults stay', maparg('wz', 'n') !=# '', 1)

call s:Load({'prefixes': {'<Leader>w': 'w', '<Leader>b': 'b'}, 'disable_bare': 0})
call s:Check('prefixes: leader prefix jumps', s:Type([1, 1], '\w"').pos, [1, 5])
call s:Check('prefixes: leader prefix backward', s:Type([1, 9], '\b"').pos, [1, 5])
call s:Check('prefixes: bare w is untouched', s:Type([1, 1], 'w').pos, [1, 5])
call s:Check('prefixes: w" is not mapped', maparg('w"', 'n'), '')
call s:Check('prefixes: e is untouched', maparg('e', 'n'), '')

call s:Load({'disable_bare': 0})
call s:Check('disable_bare=0: bare w is not mapped to Nop', maparg('w', 'n'), '')
call s:Check('disable_bare=0: w" is mapped', maparg('w"', 'n') !=# '', 1)

call s:Load({'original_key': 'o'})
call s:Check('original_key: wo is w', s:Type([1, 1], 'wo').pos, [1, 5])
call s:Check('original_key: ww is not w any more', maparg('ww', 'n'), '')

call s:Load({'no_default_mappings': 1})
call s:Check('no_default_mappings: nothing is mapped', [maparg('w"', 'n'), maparg('w', 'n')], ['', ''])
call bgewe#setup()
call s:Check('no_default_mappings: bgewe#setup() maps', maparg('w"', 'n') !=# '', 1)

call add(s:results, printf('%d cases, %d failed', len(s:results), s:failed))
call writefile(s:results, $BGEWE_OUT)
execute s:failed ? 'cquit!' : 'qall!'
