# bgewe.vim

`b` `ge` `w` `e` のあとにもう 1 文字打って、「次の何へ飛ぶか」を選ぶ Vim / Neovim プラグインです。
引用符、括弧、HTML タグ、数字に加えて、全角文字の並び、半角文字の並び、句読点といった日本語の文章向けの飛び先があります。

A Vim / Neovim plugin: type one more key after `b` `ge` `w` `e` to choose what to jump to.
Besides quotes, brackets, HTML tags and numbers, it has targets for Japanese text:
runs of full-width characters, runs of half-width characters, and Japanese punctuation.

```
w"   次の " へ               b"   前の " へ
wj   次の全角の並びの先頭へ    ej   次の全角の並びの末尾へ
w.   次の句点 ( . 。 ． ) へ   3w9  3 つ先の数字へ
ww   元の w                   bw   元の b
```

## 動作環境 / Requirements

- Vim 8.2.1978 以降、または Neovim
- 外部依存なし

## インストール / Installation

dein.vim (toml):

```toml
[[plugins]]
repo = 'oskbt/bgewe.vim'
```

lazy.nvim:

```lua
{ 'oskbt/bgewe.vim' }
```

## 使い方 / Usage

前置キーで方向と着地点が決まります。

| 前置キー | 方向 | 着地点 |
|---|---|---|
| `w` | 前方 | 先頭の文字 |
| `e` | 前方 | 末尾の文字 |
| `b` | 後方 | 先頭の文字 |
| `ge` | 後方 | 末尾の文字 |

2 文字目で飛び先を選びます。回数も付けられます（`3w"`）。ノーマルモードとビジュアルモードで使えます（セレクトモードには割り当てません）。
`'selection'` などのオプションは変更しません。

| キー | 飛び先 | Target |
|---|---|---|
| `w` | 元の動作（`ww` = `w`、`bw` = `b`、`ew` = `e`、`gew` = `ge`） | the original motion |
| `"` `'` | 引用符 | quotes |
| `(` `)` `[` `]` `{` `}` | 括弧 | brackets |
| `t` | HTML タグ | an HTML tag |
| `s` | 直前の検索パターン | the last search pattern |
| `9` `0` | 数字の並び | a number |
| `<Space>` | 空白（全角空白を含む）か行末 | white space or the end of the line |
| `.` | 句点（`.` `。` `．`） | a full stop |
| `,` | 読点（`,` `、` `，`） | a comma |
| `a` | 英字の並び | a run of letters |
| `e` | 英語の文（単語の連なり） | a run of English words |
| `j` `z` | 全角文字の並び | a run of full-width characters |
| `h` | 半角文字の並び | a run of half-width characters |
| `u` / `l` | 大文字 / 小文字の並び | a run of upper / lower case letters |
| `k` | 記号の並び | a run of symbols |

引用符と括弧は 1 文字なので、4 つの前置キーのどれでもその文字に着地します。
ビジュアルモードで後方の `"` `'` `(` `[` `{` へ飛ぶと、その文字のすぐ後ろで止まります（引用符や括弧の中身だけを選べます）。

### 素の b / ge / w / e は無効になります

`w"` のような割り当てを作ると、`w` を押したあと Vim は 2 文字目を待ちます。
待たされないよう、初期設定では素の `b` `ge` `w` `e` を無効にし、元の動作は `bw` `gew` `ww` `ew` に移しています。
`cw` や `dw` のようなオペレータのあとの `w` はそのままです。

これが合わない場合は、前置キーを変えてください（下の `g:bgewe_prefixes`）。

## 設定 / Options

読み込む前（vimrc）に設定します。

```vim
" 前置キーを変える。素の w などには触らない
let g:bgewe_prefixes = {'<Leader>w': 'w', '<Leader>e': 'e', '<Leader>b': 'b', '<Leader>ge': 'ge'}
let g:bgewe_disable_bare = 0

" 飛び先を足す・変える・消す
let g:bgewe_targets = {
      \ 'x': 'TODO\|FIXME',
      \ 'p': {'pattern': '「', 'kind': 'open'},
      \ 'q': {'pattern': '」', 'kind': 'close'},
      \ 'z': '',
      \ }

" d や y と組み合わせる（dw" で次の " の手前まで削除）
let g:bgewe_operator = 1

" 元の動作を呼ぶ 2 文字目（既定は w）
let g:bgewe_original_key = 'w'

" 割り当てを自分で作る
let g:bgewe_no_default_mappings = 1
```

`g:bgewe_targets` の値は、正規表現の文字列（`kind` は `run`）か辞書です。空文字列は既定の飛び先を消します。

| `kind` | 意味 |
|---|---|
| `run` | 文字の並び。`b` `w` は先頭、`ge` `e` は末尾に着地する |
| `open` | `(` のような 1 文字。ビジュアルモードで後方へ飛ぶと、すぐ後ろで止まる |
| `close` | `)` のような 1 文字 |

`g:bgewe_operator = 1` にすると `dw` や `yw` のあとでも 2 文字目を待つようになるので、`dw` は `dww` と打つか、`'timeoutlen'` だけ待つことになります。

## テスト / Tests

```
python tests/check.py
```

Neovim と Vim のそれぞれでテストを実行します。

## ライセンス / License

MIT
