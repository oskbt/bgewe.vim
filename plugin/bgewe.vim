" bgewe.vim - jump to the next quote, bracket, tag, number, full-width run and more
" with a second key after b / ge / w / e.
" License: MIT

if exists('g:loaded_bgewe')
  finish
endif
let g:loaded_bgewe = 1

" <Cmd> mappings: Vim 8.2.1978 or Neovim
if !has('nvim') && !has('patch-8.2.1978')
  echohl WarningMsg | echomsg 'bgewe.vim needs Vim 8.2.1978 or later, or Neovim.' | echohl None
  finish
endif

if !get(g:, 'bgewe_no_default_mappings', 0)
  call bgewe#setup()
endif
