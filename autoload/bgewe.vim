" bgewe.vim - jump to the next quote, bracket, tag, number, full-width run and more
" with a second key after b / ge / w / e.
" License: MIT

let s:save_cpo = &cpo
set cpo&vim

" ---- default targets -------------------------------------------------------
"
" kind decides where the cursor lands:
"   run    a run of characters. b / w land on its first character, ge / e on its last.
"   open   a single character such as ( or ". All four prefixes land on it.
"          In Visual mode, going backward stops just after it.
"   close  a single character such as ). All four prefixes land on it.
"
" pattern is a Vim regular expression. search_register = 1 uses the last search pattern (@/).
function! bgewe#default_targets() abort
  return {
        \ '"': {'pattern': '"', 'kind': 'open'},
        \ "'": {'pattern': "'", 'kind': 'open'},
        \ '[': {'pattern': '[', 'kind': 'open'},
        \ '{': {'pattern': '{', 'kind': 'open'},
        \ '(': {'pattern': '(', 'kind': 'open'},
        \ ']': {'pattern': ']', 'kind': 'close'},
        \ '}': {'pattern': '}', 'kind': 'close'},
        \ ')': {'pattern': ')', 'kind': 'close'},
        \ 't': {'pattern': '<.\{-}>', 'kind': 'run'},
        \ 's': {'search_register': 1, 'kind': 'run'},
        \ '9': {'pattern': '\d\+', 'kind': 'run'},
        \ '0': {'pattern': '\d\+', 'kind': 'run'},
        \ ' ': {'pattern': '　\+\|[[:space:]]\+\|[[:blank:]]\+\|$', 'kind': 'run'},
        \ '.': {'pattern': '\.\|。\|．', 'kind': 'run'},
        \ ',': {'pattern': ',\|、\|，', 'kind': 'run'},
        \ 'a': {'pattern': '\a\+', 'kind': 'run'},
        \ 'e': {'pattern': '\a\(\ \=\a\+[.,]\=\)\+', 'kind': 'run'},
        \ 'j': {'pattern': '[^\x01-\x7E]\+', 'kind': 'run'},
        \ 'z': {'pattern': '[^\x01-\x7E]\+', 'kind': 'run'},
        \ 'h': {'pattern': '[\x01-\x7E]\+', 'kind': 'run'},
        \ 'u': {'pattern': '[[:upper:]]\+', 'kind': 'run'},
        \ 'l': {'pattern': '[[:lower:]]\+', 'kind': 'run'},
        \ 'k': {'pattern': '[!"#$%&''()=~|\-\^`@[{+;*:\]}<,>.?/\_]\+', 'kind': 'run'},
        \ }
endfunction

" prefix key -> the motion it extends
function! bgewe#default_prefixes() abort
  return {'b': 'b', 'ge': 'ge', 'w': 'w', 'e': 'e'}
endfunction

" [search() flags, move one character right afterwards in Visual mode]
let s:rules = {
      \ 'run':   {'b': ['b', 0], 'ge': ['be', 1], 'w': ['', 0], 'e': ['e', 1]},
      \ 'open':  {'b': ['b', 1], 'ge': ['b', 1],  'w': ['', 0], 'e': ['', 0]},
      \ 'close': {'b': ['b', 0], 'ge': ['b', 0],  'w': ['', 0], 'e': ['', 0]},
      \ }

let s:jumps = []

" ---- options ---------------------------------------------------------------
function! s:opt(name, default) abort
  return get(g:, 'bgewe_' . a:name, a:default)
endfunction

function! s:targets() abort
  let l:t = bgewe#default_targets()
  for [l:key, l:val] in items(s:opt('targets', {}))
    if type(l:val) == v:t_string
      if l:val ==# ''
        silent! call remove(l:t, l:key)
      else
        let l:t[l:key] = {'pattern': l:val, 'kind': 'run'}
      endif
    elseif type(l:val) == v:t_dict
      let l:t[l:key] = extend({'kind': 'run'}, l:val)
    endif
  endfor
  return l:t
endfunction

" a key as it must be written on the left side of a mapping
function! s:lhs(key) abort
  let l:k = substitute(a:key, '<', '<lt>', 'g')
  let l:k = substitute(l:k, ' ', '<Space>', 'g')
  let l:k = substitute(l:k, '|', '<Bar>', 'g')
  let l:k = substitute(l:k, '\\', '<Bslash>', 'g')
  return l:k
endfunction

" ---- mappings --------------------------------------------------------------
function! bgewe#setup() abort
  let l:prefixes = s:opt('prefixes', bgewe#default_prefixes())
  let l:targets = s:targets()
  " Visual mode only: in Select mode w, b, e and g must stay keys that type over the selection
  let l:vmap = 'xnoremap'
  let l:operator = s:opt('operator', 0)
  let l:original = s:opt('original_key', 'w')
  let s:jumps = []

  for [l:prefix, l:motion] in items(l:prefixes)
    if !has_key(s:rules.run, l:motion)
      echohl WarningMsg | echomsg 'bgewe: unknown motion for prefix ' . l:prefix . ': ' . l:motion | echohl None
      continue
    endif

    if s:opt('disable_bare', 1)
      " without this, the bare key would wait 'timeoutlen' for a second key
      execute 'nnoremap ' . l:prefix . ' <Nop>'
      execute l:vmap . ' ' . l:prefix . ' <Nop>'
    endif

    if l:original !=# ''
      execute 'nnoremap ' . l:prefix . s:lhs(l:original) . ' ' . l:motion
      execute l:vmap . ' ' . l:prefix . s:lhs(l:original) . ' ' . l:motion
      if l:operator
        execute 'onoremap ' . l:prefix . s:lhs(l:original) . ' ' . l:motion
      endif
    endif

    for [l:key, l:target] in items(l:targets)
      if l:key ==# l:original || !has_key(s:rules, get(l:target, 'kind', ''))
        continue
      endif
      let l:rule = s:rules[l:target.kind][l:motion]
      call add(s:jumps, {'target': l:target, 'flags': l:rule[0], 'right': l:rule[1]})
      let l:id = len(s:jumps) - 1
      let l:lhs = l:prefix . s:lhs(l:key)
      execute printf('nnoremap <silent> %s <Cmd>call bgewe#jump(%d, "n")<CR>', l:lhs, l:id)
      execute printf('%s <silent> %s <Cmd>call bgewe#jump(%d, "v")<CR>', l:vmap, l:lhs, l:id)
      if l:operator
        execute printf('onoremap <silent> %s <Cmd>call bgewe#jump(%d, "o")<CR>', l:lhs, l:id)
      endif
    endfor
  endfor
endfunction

" ---- the jump --------------------------------------------------------------
function! s:pattern(target) abort
  return get(a:target, 'search_register', 0) ? getreg('/') : a:target.pattern
endfunction

function! bgewe#jump(id, mode) abort
  let l:jump = s:jumps[a:id]
  let l:count = v:count
  let l:pattern = s:pattern(l:jump.target)

  if a:mode ==# 'o'
    " an operator works up to the cursor. For a jump to the last character of a run, select the text
    " instead, so that this character is taken in (as with the built-in e and ge)
    if l:jump.flags =~# 'e'
      normal! v
      if l:jump.flags =~# 'b' && &selection ==# 'exclusive'
        " an exclusive selection leaves out its last character: widen the starting end
        normal! olo
      endif
    endif
  elseif a:mode ==# 'v'
    " leave Visual mode and come back, so that the '< and '> marks are set to the selection so far
    execute "normal! \<Esc>gv"
  endif

  for l:i in range(l:count > 1 ? l:count : 1)
    call search(l:pattern, l:jump.flags)
  endfor

  if a:mode ==# 'o'
    if l:jump.flags ==# 'e' && &selection ==# 'exclusive'
      normal! l
    elseif l:jump.right && l:jump.flags ==# 'b'
      " going backward to an opening character stops just after it, as in Visual mode
      normal! l
    endif
  elseif a:mode ==# 'v'
    " 'selection' is left as it is
    if l:jump.right
      " exclusive: step right to take in the character landed on.
      " Going backward to an opening character stops just after it with either setting
      if &selection !=# 'inclusive' || l:jump.flags ==# 'b'
        normal! l
      endif
    elseif &selection ==# 'inclusive' && l:jump.flags !~# 'b'
      " with an inclusive selection the character under the cursor is selected too.
      " step back so that the same text is selected as with selection=exclusive
      if col('.') > 1 && (line('.') > line('v') || (line('.') == line('v') && col('.') > col('v')))
        normal! h
      endif
    endif
  endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
