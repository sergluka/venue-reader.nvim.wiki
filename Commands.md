# Decoded yank and server commands

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Decoded yank and the dictionary chooser use structured `fix.decode` results and
`fix.listDictionaries`. The plugin reports missing commands
or unsupported results without retrying through a different interface.

| Command | Result |
| --- | --- |
| `:VenueReader yank [register]` | Decode the cursor field into a text register |
| `:10,20VenueReader yank a` | Decode the inclusive line range into register `a` |
| `:VenueReader dictionary` | Choose from server-supplied names and labels using `vim.ui.select` |
| `:VenueReader dictionary FIX.4.4` | Select that dictionary for the server session |
| `:VenueReader settings` | Native floating preview of committed effective settings, sources and warnings |
| `:VenueReader tag 35` | Native Markdown preview for `MsgType(35)` |
| `:VenueReader tag 54 1` | Tag/value reference for `Side(54) = 1` |

Only yank accepts an Ex range. Tag numbers are positive decimal u32 integers;
optional values remain strings. Ex arguments use normal escaped spaces.
Settings are a one-shot committed snapshot. Dictionary selection is session-wide;
project/modeline overrides retain precedence. A chooser submits the selected name
against the server's current registry, which may have changed while the UI was open.

Yank/settings require a named FIX buffer with its native client attached and its
server configuration ready. Tag/dictionary also work without a FIX document:
they reuse the current owned client or resolve the configured root for the
invoking buffer. By default the root is cwd's nearest `.venue-reader.toml`,
otherwise cwd; native `root_dir` can supply another rule. A new session starts unattached through
native LSP and can be reused by later FIX buffers. These commands do not change an
unrelated buffer's filetype. Native stop/restart also manage these sessions.
Configuration-not-ready errors are reported without polling; invoke the command
again after configuration completes.

Optional mappings use the plugin's normal/Visual `<Plug>(VenueReaderYank)`:

```lua
vim.keymap.set({ "n", "x" }, "<leader>y", "<Plug>(VenueReaderYank)")
```

In Normal mode it is a native `g@` operator: motions, text objects, counts and
repeat use Neovim. In Visual mode it captures characterwise, linewise or blockwise
geometry before leaving Visual mode. The server decodes fields intersecting the
selection. Source text, cursor and view remain intact. Block output preserves each
source row, including empty rows, and uses the decoded text's native register
width. Virtual padding adds no source bytes. Server limits apply to the entire
selection; blockwise performs one cap lookup before constructing row ranges and
sends one batched decode request. There is no request splitting or local FIX parsing.

Without a register argument, yank writes register `0`, makes it unnamed, and
mirrors to `+` for `clipboard=unnamedplus` and `*` for `clipboard=unnamed` (both
when configured). Explicit command/Lua registers use only that destination;
uppercase named registers append natively and leave register `0` unchanged.
Read-only/search/expression destinations are rejected; `_` discards the operation.
Paste normally with `p`/`P`, including into a new buffer.

Mappings capture `v:register`. Unnamed or the clipboard-implied default (`+` for
unnamedplus, otherwise `*` for unnamed) follows the default policy above.
Neovim does not expose whether that value came from an explicit prefix; use
`:VenueReader yank +` or `yank({ register = "+" })` for an exact clipboard-only
write. Other mapping register prefixes remain explicit.

Late answers after edits, rename, detach, configuration changes, changed internal
target registers or a newer yank are discarded. An external clipboard change
alone does not cancel the requested write. Errors, malformed answers and all-empty
results leave registers unchanged before commit. Clipboard writes use the native
provider; failures can partially succeed and some providers only emit warnings.
The plugin does not claim atomic clipboard updates.

`commands.timeout_ms` is a finite positive integer (default 5000). The deadline
starts when the operation is created and covers root resolution, client
acquisition, bootstrap and requests. Time spent choosing in `vim.ui.select` is
excluded. A root resolver that never calls back times out; late resolution cannot
start a client solely for the expired command.
Timeouts cancel native outstanding requests; late answers do not write registers
or open previews.

Equivalent Lua helpers:

```lua
local venue = require("venue-reader")
venue.yank() -- Cursor field; or { mode = "line", first = 10, last = 20, register = "a" }
venue.dictionary() -- Or an exact name
venue.settings()
venue.tag(54, "1")
```

## Lua helper reference

Use `require("venue-reader")` for the public module.

| Function | Purpose |
| --- | --- |
| `setup(opts)` | Configure and enable the adapter |
| `start()`, `stop()`, `restart()` | Native lifecycle helpers described in [Usage](https://github.com/sergluka/venue-reader.nvim/wiki/Usage) |
| `status([bufnr])` | Return session, acquisition, annotation and Tree-sitter state |
| `install("server", version)` | Install the given stable version in the supported major, or pass `"latest"`. Omitting the version or calling `install()` selects the latest compatible release. |
| `install("grammar")` | Install the optional parser. |
| `summary(mode)` | Select `front`, `above`, `hidden`, `codelens` or `off` |
| `current_summary([opts])` | Cached cursor-row text, chunks or statusline content |
| `yank([opts])` | Decode a cursor field, line range or live Visual selection |
| `operator()` | Expression mapping for the decoded `g@` operator |
| `dictionary([name])` | Choose or select a dictionary |
| `settings()` | Preview committed effective settings |
| `tag(number[, value])` | Preview a tag/value reference |
| `textobject(kind)` | Select a tag, value, field, message or comment through Tree-sitter |

Line bounds in Lua yank options are inclusive and one-based. Omitted line bounds
use the cursor line. `mode = "visual"` requires a live Visual selection.
For example:

```lua
require("venue-reader").yank({
  mode = "line", first = 10, last = 20, register = "a",
})
```

For lifecycle commands and retries, see
[Usage](https://github.com/sergluka/venue-reader.nvim/wiki/Usage).
For structural mappings, see
[Tree-sitter](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter).

## In-editor help

Use `:help venue-reader-commands` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-commands.txt) covers the same topic in Vim help format.

`current_summary({ winid = 0, format = "text" })` returns cached cursor-row text.
Use `format = "chunks"` for virtual text or `"statusline"` for escaped highlighted
statusline/winbar content. See [Summaries](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries).
