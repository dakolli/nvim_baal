# nvim_baal

Minimal Neovim/Vim support for the **Baal** programming language (`.baal`).

**Repository:** <https://github.com/dakolli/nvim_baal>

The upstream Baal author plans official VSCode, Emacs and Vim/Neovim support, and
notes that Swift highlighting is a decent stopgap. Until then, this is a small,
dependency-free plugin that gives Baal real syntax highlighting and filetype
detection.

## Related repositories

- **Baal upstream (language and compiler):** <https://github.com/Toyz/baal>
- **This plugin:** <https://github.com/dakolli/nvim_baal>

The syntax tables are generated from the upstream Baal source. If you track a
fork, point `BAAL_ROOT` at that checkout when syncing (see
[Keeping in sync](#keeping-in-sync)).

## What you get

- `*.baal` (including `build.baal`) is detected as filetype `baal`.
- Syntax highlighting for:
  - line comments `//` and block comments `/* ... */`
  - strings, `f"..."` interpolated strings, byte literals `b'a'`, name literals `'Idle'`
  - decimal/hex/binary integers, float literals, `_` separators
  - every real keyword from the upstream lexer (`baalc/Lexer/Lexer.baal` in Toyz/baal)
  - builtin types (`i8`...`u128`, `f32`/`f64`, `bool`, `str`, `name`, `Error`, `Self`)
  - attributes `@order`, `@inline`, `@cfg`, `@Test`, ...
  - functions: declarations (`fn<T> Name`) and calls
  - operators, ranges, and delimiters
- `commentstring` / `comments`, so `gcc` / `gc` and `Comment.nvim` work.

## Install

Pick one. The plugin needs no build step and no Lua module.

### lazy.nvim

```lua
{
  "dakolli/nvim_baal",
  lazy = false,
  init = function()
    vim.filetype.add({ extension = { baal = "baal" } })
  end,
},
```

`lazy = false` is deliberate: the plugin is tiny, and it must already be on the
runtimepath when Neovim detects the filetype. The `init` line registers the
extension immediately, so it works regardless of when the plugin is added to the
runtimepath. If you prefer lazy-loading, load on the `baal` filetype:

```lua
{
  "dakolli/nvim_baal",
  ft = "baal",
  init = function()
    vim.filetype.add({ extension = { baal = "baal" } })
  end,
},
```

### Native package (no plugin manager)

Clone into a Neovim `start` package directory. Neovim adds `start` packages to the
runtimepath at startup, including `ftdetect/`, so no `init.lua` change is needed:

```sh
git clone https://github.com/dakolli/nvim_baal.git \
  "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/pack/plugins/start/nvim_baal"
```

### packer.nvim

```lua
use("dakolli/nvim_baal")
```

### vim-plug

```vim
Plug 'dakolli/nvim_baal'
```

### Try it without installing

```sh
git clone https://github.com/dakolli/nvim_baal.git
nvim -u NONE \
  --cmd "set rtp^=$PWD/nvim_baal" \
  -c 'filetype plugin on' \
  -c 'syntax on' \
  some_file.baal
```

## Swift fallback

If you only want *some* colour right now and do not want a Baal plugin, map the
extension to Swift:

```lua
vim.filetype.add({ extension = { baal = "swift" } })
```

or per buffer: `:set syntax=swift`. Baal syntax is close enough to Swift to look
plausible, but keywords such as `component`, `system`, `each`, `where`, `by`,
`guard` and `raw` will not be treated as Baal.

## Layout

```text
nvim_baal/
├── ftdetect/baal.vim   *.baal -> filetype baal
├── ftplugin/baal.vim   commentstring and comment leaders
├── syntax/baal.vim     the highlighting
├── tools/sync.lua      regenerates the keyword/type tables
├── Makefile            make test / sync / check
├── test/sample.baal    a syntax sample (not meant to compile)
├── test/check.lua      headless assertion harness
└── .github/workflows/  CI and the weekly upstream sync
```

## Test it

From the plugin root:

```sh
nvim --headless -u NONE \
  --cmd 'set rtp^=.' \
  -c 'filetype plugin indent on' \
  -c 'syntax on' \
  -c 'edit test/sample.baal' \
  -c 'luafile test/check.lua'
```

Or simply `make test` from the plugin root.

Expected last line: `ALL OK`. The harness checks the filetype, the syntax name,
one token of each kind, and that keywords do not leak into comments or strings.

## Keeping in sync

The keyword and builtin-type lines in `syntax/baal.vim` are generated from the
Baal source. They live between these markers, and everything outside them is
hand-written:

```vim
" BEGIN GENERATED keywords
...
" END GENERATED keywords
```

Regenerate or check them against a checkout of Baal:

```sh
git clone --depth 1 https://github.com/Toyz/baal.git ../baal
make sync BAAL_ROOT=../baal    # rewrite the generated block
make check BAAL_ROOT=../baal   # exit 1 if it is stale
```

The `sync-baal-syntax` GitHub Action does this weekly against
<https://github.com/Toyz/baal> and opens a PR when the tables change. If your
repository does not allow Actions to create pull requests, enable
*Settings → Actions → General → Allow GitHub Actions to create and approve pull
requests*, or run `make check` before a release.

Only keywords and builtin types are generated. Comments, strings, numbers,
operators and the `fn` matcher stay hand-written because they are structural
rather than data tables.

## Limits

- It is regex highlighting, not a parser. Baal uses contextual words
  (`abstract as at by each is where with without`); they are coloured wherever
  they appear, so a variable with one of those names is also coloured.
- `f"..."` holes are coloured as part of the string; expressions inside `{...}`
  are not parsed.
- No tree-sitter grammar, no indentation file, no LSP. Baal's `lsp/Main.baal` is
  a separate program and is not wired up here.
- `fn` is implemented as a match (not a keyword) so the declared name can be
  coloured via `nextgroup`; the colour is still `Keyword`.

## Notes for upstreaming

If Baal gains an official Vim/Neovim runtime, this repository is a reasonable
starting point: move `syntax/baal.vim` into the runtime's `syntax/`, and replace
the regexes with a tree-sitter grammar once one exists. The keyword list and
literal rules are taken from the upstream [Baal source](https://github.com/Toyz/baal)
(`baalc/Lexer/Lexer.baal`).
