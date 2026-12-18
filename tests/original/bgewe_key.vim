function! JumpSearch(target,flag)

  let &selection = "exclusive"

  let l:exe = "call search('".a:target."','".a:flag."')"

if v:count > 1
let i = 1
let l:exetimes = l:exe

 while i < v:count
 let l:exetimes = l:exetimes ." \<Bar> ". l:exe
 let i += 1
endwhile
  let l:exetimes = "\<ESC>:" .l:exetimes . "\<CR>"
  return l:exetimes
else
  let l:exe = ":" . l:exe . "\<CR>"
  return l:exe
endif

endfunction


function! VJumpSearch(target,flag,endmove)

  let &selection = "exclusive"

  let l:exe = "call search('".a:target."','".a:flag."')"

if v:count > 1

  let i = 1
  let l:exetimes = l:exe

  while i < v:count
   let l:exetimes = l:exetimes ." \<Bar> ". l:exe
   let i += 1
  endwhile

  let l:exetimes = ":\<C-U>exe \"normal! gv\" \<Bar> " .l:exetimes . "\<CR>".a:endmove
  return l:exetimes

else

  let l:exe = ":\<C-U>exe \"normal! gv\" \<Bar> " . l:exe . "\<CR>" . a:endmove
  return l:exe

endif

endfunction

nnoremap b <Nop>
nnoremap ge <Nop>
nnoremap w <Nop>
nnoremap e <Nop>

" nmap <S-w> b
" vmap <S-w> b
" nmap <S-e> ge
" vmap <S-e> ge
" nmap <S-b> ge
" vmap <S-b> ge

vnoremap b <Nop>
vnoremap ge <Nop>
vnoremap w <Nop>
vnoremap e <Nop>

nnoremap bw b
nnoremap gew ge
nnoremap ww w
nnoremap ew e

vnoremap bw b
vnoremap gew ge
vnoremap ww w
vnoremap ew e

nnoremap <expr> <silent> b" JumpSearch('"','b')
nnoremap <expr> <silent> ge" JumpSearch('"','b')
nnoremap <expr> <silent> w" JumpSearch('"','')
nnoremap <expr> <silent> e" JumpSearch('"','')
vnoremap <expr> <silent> b" VJumpSearch('"','b','l')
vnoremap <expr> <silent> ge" VJumpSearch('"','b','l')
vnoremap <expr> <silent> w" VJumpSearch('"','','')
vnoremap <expr> <silent> e" VJumpSearch('"','','')

nnoremap <expr> <silent> b' JumpSearch("''",'b')
nnoremap <expr> <silent> ge' JumpSearch("''",'b')
nnoremap <expr> <silent> w' JumpSearch("''",'')
nnoremap <expr> <silent> e' JumpSearch("''",'')
vnoremap <expr> <silent> b' VJumpSearch("''",'b','l')
vnoremap <expr> <silent> ge' VJumpSearch("''",'b','l')
vnoremap <expr> <silent> w' VJumpSearch("''",'','')
vnoremap <expr> <silent> e' VJumpSearch("''",'','')

nnoremap <expr> <silent> bt JumpSearch('<.\{-}>','b')
nnoremap <expr> <silent> get JumpSearch('<.\{-}>','be')
nnoremap <expr> <silent> wt JumpSearch('<.\{-}>','')
nnoremap <expr> <silent> et JumpSearch('<.\{-}>','e')
vnoremap <expr> <silent> bt VJumpSearch('<.\{-}>','b','')
vnoremap <expr> <silent> get VJumpSearch('<.\{-}>','be','l')
vnoremap <expr> <silent> wt VJumpSearch('<.\{-}>','','')
vnoremap <expr> <silent> et VJumpSearch('<.\{-}>','e','l')

nnoremap <expr> <silent> b[ JumpSearch('[','b')
nnoremap <expr> <silent> ge[ JumpSearch('[','b')
nnoremap <expr> <silent> w[ JumpSearch('[','')
nnoremap <expr> <silent> e[ JumpSearch('[','')
vnoremap <expr> <silent> b[ VJumpSearch('[','b','l')
vnoremap <expr> <silent> ge[ VJumpSearch('[','b','l')
vnoremap <expr> <silent> w[ VJumpSearch('[','','')
vnoremap <expr> <silent> e[ VJumpSearch('[','','')
nnoremap <expr> <silent> b] JumpSearch(']','b')
nnoremap <expr> <silent> ge] JumpSearch(']','b')
nnoremap <expr> <silent> w] JumpSearch(']','')
nnoremap <expr> <silent> e] JumpSearch(']','')
vnoremap <expr> <silent> b] VJumpSearch(']','b','')
vnoremap <expr> <silent> ge] VJumpSearch(']','b','')
vnoremap <expr> <silent> w] VJumpSearch(']','','')
vnoremap <expr> <silent> e] VJumpSearch(']','','')

nnoremap <expr> <silent> b{ JumpSearch('{','b')
nnoremap <expr> <silent> ge{ JumpSearch('{','b')
nnoremap <expr> <silent> w{ JumpSearch('{','')
nnoremap <expr> <silent> e{ JumpSearch('{','')
vnoremap <expr> <silent> b{ VJumpSearch('{','b','l')
vnoremap <expr> <silent> ge{ VJumpSearch('{','b','l')
vnoremap <expr> <silent> w{ VJumpSearch('{','','')
vnoremap <expr> <silent> e{ VJumpSearch('{','','')
nnoremap <expr> <silent> b} JumpSearch('}','b')
nnoremap <expr> <silent> ge} JumpSearch('}','b')
nnoremap <expr> <silent> w} JumpSearch('}','')
nnoremap <expr> <silent> e} JumpSearch('}','')
vnoremap <expr> <silent> b} VJumpSearch('}','b','')
vnoremap <expr> <silent> ge} VJumpSearch('}','b','')
vnoremap <expr> <silent> w} VJumpSearch('}','','')
vnoremap <expr> <silent> e} VJumpSearch('}','','')

nnoremap <expr> <silent> b( JumpSearch('(','b')
nnoremap <expr> <silent> ge( JumpSearch('(','b')
nnoremap <expr> <silent> w( JumpSearch('(','')
nnoremap <expr> <silent> e( JumpSearch('(','')
vnoremap <expr> <silent> b( VJumpSearch('(','b','l')
vnoremap <expr> <silent> ge( VJumpSearch('(','b','l')
vnoremap <expr> <silent> w( VJumpSearch('(','','')
vnoremap <expr> <silent> e( VJumpSearch('(','','')
nnoremap <expr> <silent> b) JumpSearch(')','b')
nnoremap <expr> <silent> ge) JumpSearch(')','b')
nnoremap <expr> <silent> w) JumpSearch(')','')
nnoremap <expr> <silent> e) JumpSearch(')','')
vnoremap <expr> <silent> b) VJumpSearch(')','b','')
vnoremap <expr> <silent> ge) VJumpSearch(')','b','')
vnoremap <expr> <silent> w) VJumpSearch(')','','')
vnoremap <expr> <silent> e) VJumpSearch(')','','')

nnoremap <expr> <silent> bs JumpSearch(getreg('/'),'b')
nnoremap <expr> <silent> ges JumpSearch(getreg('/'),'be')
nnoremap <expr> <silent> ws JumpSearch(getreg('/'),'')
nnoremap <expr> <silent> es JumpSearch(getreg('/'),'e')
vnoremap <expr> <silent> bs VJumpSearch(getreg('/'),'b','')
vnoremap <expr> <silent> ges VJumpSearch(getreg('/'),'be','l')
vnoremap <expr> <silent> ws VJumpSearch(getreg('/'),'','')
vnoremap <expr> <silent> es VJumpSearch(getreg('/'),'e','l')

nnoremap <expr> <silent> b9 JumpSearch('\d\+','b')
nnoremap <expr> <silent> ge9 JumpSearch('\d\+','be')
nnoremap <expr> <silent> w9 JumpSearch('\d\+','')
nnoremap <expr> <silent> e9 JumpSearch('\d\+','e')
vnoremap <expr> <silent> b9 VJumpSearch('\d\+','b','')
vnoremap <expr> <silent> ge9 VJumpSearch('\d\+','be','l')
vnoremap <expr> <silent> w9 VJumpSearch('\d\+','','')
vnoremap <expr> <silent> e9 VJumpSearch('\d\+','e','l')

nnoremap <expr> <silent> b0 JumpSearch('\d\+','b')
nnoremap <expr> <silent> ge0 JumpSearch('\d\+','be')
nnoremap <expr> <silent> w0 JumpSearch('\d\+','')
nnoremap <expr> <silent> e0 JumpSearch('\d\+','e')
vnoremap <expr> <silent> b0 VJumpSearch('\d\+','b','')
vnoremap <expr> <silent> ge0 VJumpSearch('\d\+','be','l')
vnoremap <expr> <silent> w0 VJumpSearch('\d\+','','')
vnoremap <expr> <silent> e0 VJumpSearch('\d\+','e','l')

nnoremap <expr> <silent> b<space> JumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','b')
nnoremap <expr> <silent> ge<space> JumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','be')
nnoremap <expr> <silent> w<space> JumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','')
nnoremap <expr> <silent> e<space> JumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','e')
vnoremap <expr> <silent> b<space> VJumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','b','')
vnoremap <expr> <silent> ge<space> VJumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','be','l')
vnoremap <expr> <silent> w<space> VJumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','','')
vnoremap <expr> <silent> e<space> VJumpSearch('　\+\\|[[:space:]]\+\\|[[:blank:]]\+\\|$','e','l')

nnoremap <expr> <silent> b. JumpSearch('\.\\|。\\|．','b')
nnoremap <expr> <silent> ge. JumpSearch('\.\\|。\\|．','be')
nnoremap <expr> <silent> w. JumpSearch('\.\\|。\\|．','')
nnoremap <expr> <silent> e. JumpSearch('\.\\|。\\|．','e')
vnoremap <expr> <silent> b. VJumpSearch('\.\\|。\\|．','b','')
vnoremap <expr> <silent> ge. VJumpSearch('\.\\|。\\|．','be','l')
vnoremap <expr> <silent> w. VJumpSearch('\.\\|。\\|．','','')
vnoremap <expr> <silent> e. VJumpSearch('\.\\|。\\|．','e','l')

nnoremap <expr> <silent> b, JumpSearch(',\\|、\\|，','b')
nnoremap <expr> <silent> ge, JumpSearch(',\\|、\\|，','be')
nnoremap <expr> <silent> w, JumpSearch(',\\|、\\|，','')
nnoremap <expr> <silent> e, JumpSearch(',\\|、\\|，','e')
vnoremap <expr> <silent> b, VJumpSearch(',\\|、\\|，','b','')
vnoremap <expr> <silent> ge, VJumpSearch(',\\|、\\|，','be','l')
vnoremap <expr> <silent> w, VJumpSearch(',\\|、\\|，','','')
vnoremap <expr> <silent> e, VJumpSearch(',\\|、\\|，','e','l')

nnoremap <expr> <silent> ba JumpSearch('\a\+','b')
nnoremap <expr> <silent> gea JumpSearch('\a\+','be')
nnoremap <expr> <silent> wa JumpSearch('\a\+','')
nnoremap <expr> <silent> ea JumpSearch('\a\+','e')
vnoremap <expr> <silent> ba VJumpSearch('\a\+','b','')
vnoremap <expr> <silent> gea VJumpSearch('\a\+','be','l')
vnoremap <expr> <silent> wa VJumpSearch('\a\+','','')
vnoremap <expr> <silent> ea VJumpSearch('\a\+','e','l')

nnoremap <expr> <silent> be JumpSearch('\a\(\ \=\a\+[.,]\=\)\+','b')
nnoremap <expr> <silent> gee JumpSearch('\a\(\ \=\a\+[.,]\=\)\+','be')
nnoremap <expr> <silent> we JumpSearch('\a\(\ \=\a\+[.,]\=\)\+','')
nnoremap <expr> <silent> ee JumpSearch('\a\(\ \=\a\+[.,]\=\)\+','e')
vnoremap <expr> <silent> be VJumpSearch('\a\(\ \=\a\+[.,]\=\)\+','b','')
vnoremap <expr> <silent> gee VJumpSearch('\a\(\ \=\a\+[.,]\=\)\+','be','l')
vnoremap <expr> <silent> we VJumpSearch('\a\(\ \=\a\+[.,]\=\)\+','','')
vnoremap <expr> <silent> ee VJumpSearch('\a\(\ \=\a\+[.,]\=\)\+','e','l')

nnoremap <expr> <silent> bj JumpSearch('[^\x01-\x7E]\+','b')
nnoremap <expr> <silent> gej JumpSearch('[^\x01-\x7E]\+','be')
nnoremap <expr> <silent> wj JumpSearch('[^\x01-\x7E]\+','')
nnoremap <expr> <silent> ej JumpSearch('[^\x01-\x7E]\+','e')
vnoremap <expr> <silent> bj VJumpSearch('[^\x01-\x7E]\+','b','')
vnoremap <expr> <silent> gej VJumpSearch('[^\x01-\x7E]\+','be','l')
vnoremap <expr> <silent> wj VJumpSearch('[^\x01-\x7E]\+','','')
vnoremap <expr> <silent> ej VJumpSearch('[^\x01-\x7E]\+','e','l')

nnoremap <expr> <silent> bu JumpSearch('[[:upper:]]\+','b')
nnoremap <expr> <silent> geu JumpSearch('[[:upper:]]\+','be')
nnoremap <expr> <silent> wu JumpSearch('[[:upper:]]\+','')
nnoremap <expr> <silent> eu JumpSearch('[[:upper:]]\+','e')
vnoremap <expr> <silent> bu VJumpSearch('[[:upper:]]\+','b','')
vnoremap <expr> <silent> geu VJumpSearch('[[:upper:]]\+','be','l')
vnoremap <expr> <silent> wu VJumpSearch('[[:upper:]]\+','','')
vnoremap <expr> <silent> eu VJumpSearch('[[:upper:]]\+','e','l')

nnoremap <expr> <silent> bl JumpSearch('[[:lower:]]\+','b')
nnoremap <expr> <silent> gel JumpSearch('[[:lower:]]\+','be')
nnoremap <expr> <silent> wl JumpSearch('[[:lower:]]\+','')
nnoremap <expr> <silent> el JumpSearch('[[:lower:]]\+','e')
vnoremap <expr> <silent> bl VJumpSearch('[[:lower:]]\+','b','')
vnoremap <expr> <silent> gel VJumpSearch('[[:lower:]]\+','be','l')
vnoremap <expr> <silent> wl VJumpSearch('[[:lower:]]\+','','')
vnoremap <expr> <silent> el VJumpSearch('[[:lower:]]\+','e','l')

nnoremap <expr> <silent> bk JumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'b')
nnoremap <expr> <silent> gek JumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'be')
nnoremap <expr> <silent> wk JumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'')
nnoremap <expr> <silent> ek JumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'e')
vnoremap <expr> <silent> bk VJumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'b','')
vnoremap <expr> <silent> gek VJumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'be','l')
vnoremap <expr> <silent> wk VJumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'','')
vnoremap <expr> <silent> ek VJumpSearch("[\!\"\#\$\%\&''\(\)\=\~\|\\-\\^\`\@\[\{\+\;\*\:\\]\}\<\,\>\.\?\/\\\_]\\+",'e','l')

nnoremap <expr> <silent> bh JumpSearch('[\x01-\x7E]\+','b')
nnoremap <expr> <silent> geh JumpSearch('[\x01-\x7E]\+','be')
nnoremap <expr> <silent> wh JumpSearch('[\x01-\x7E]\+','')
nnoremap <expr> <silent> eh JumpSearch('[\x01-\x7E]\+','e')
vnoremap <expr> <silent> bh VJumpSearch('[\x01-\x7E]\+','b','')
vnoremap <expr> <silent> geh VJumpSearch('[\x01-\x7E]\+','be','l')
vnoremap <expr> <silent> wh VJumpSearch('[\x01-\x7E]\+','','')
vnoremap <expr> <silent> eh VJumpSearch('[\x01-\x7E]\+','e','l')

nnoremap <expr> <silent> bz JumpSearch('[^\x01-\x7E]\+','b')
nnoremap <expr> <silent> gez JumpSearch('[^\x01-\x7E]\+','be')
nnoremap <expr> <silent> wz JumpSearch('[^\x01-\x7E]\+','')
nnoremap <expr> <silent> ez JumpSearch('[^\x01-\x7E]\+','e')
vnoremap <expr> <silent> bz VJumpSearch('[^\x01-\x7E]\+','b','')
vnoremap <expr> <silent> gez VJumpSearch('[^\x01-\x7E]\+','be','l')
vnoremap <expr> <silent> wz VJumpSearch('[^\x01-\x7E]\+','','')
vnoremap <expr> <silent> ez VJumpSearch('[^\x01-\x7E]\+','e','l')

