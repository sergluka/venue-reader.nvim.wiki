# Optional Tree-sitter syntax and navigation

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Tree-sitter provides base syntax highlighting before and after LSP responses.
It does not decode fields, generate summaries or extend the server's processing
limits. Named and unnamed normal buffers with `filetype=fix` can use it; only
LSP attachment requires a document name. Native semantic highlighting keeps its
normal priority over the syntax layer.

A compatible installed FIX parser is reused without a manager or download.
Compatibility is checked by native parser loading and the effective highlights
query. Textobject queries are loaded on selection; their errors do not disable
base highlighting. If the parser is missing, the plugin can install the [pinned grammar](https://github.com/sergluka/venue-reader.nvim/blob/master/lua/venue-reader/grammar.json)
asynchronously through nvim-treesitter **main**. Its Tree-sitter CLI, C compiler,
`curl` and `tar` requirements apply; see the manager's installation instructions.
The plugin preserves existing parser recipes and the manager's install directory.
It does not automatically upgrade or replace an incompatible installed parser.

Tree-sitter is optional. Missing dependencies, network or build failures leave
LSP available. One plugin warning is reported per failed installation attempt;
upstream manager output is independent. After fixing the cause, run
`:VenueReader install grammar`. Concurrent requests share the pending install.
A query-only/incomplete manager installation or incompatible parser may need
manual repair and a Neovim restart; retry does not force an overwrite.

For lazy.nvim, optional dependencies can be loaded before setup as follows:

```lua
{
  "sergluka/venue-reader.nvim",
  dependencies = {
    { "nvim-treesitter/nvim-treesitter", branch = "main" },
    { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
  },
  opts = {},
}
```

The manager is needed only for installation; textobjects is needed only for
selection helpers. Neither plugin is bootstrapped automatically. If the manager
loads after an acquisition failure, run `:VenueReader install grammar` explicitly.
Tested dependency revisions are in [tests/dependencies.json](https://github.com/sergluka/venue-reader.nvim/blob/master/tests/dependencies.json).

## Disable or limit Tree-sitter

Set `treesitter.enabled = false` to disable this adapter's Tree-sitter features,
or `treesitter.auto_install = false` to reuse installed parsers without downloading.
An enabled predicate can reuse your existing large-file policy without scanning
buffer contents:

```lua
require("venue-reader").setup({
  treesitter = {
    enabled = function(bufnr)
      return vim.b[bufnr].large_file ~= true -- Use your own large-file flag.
    end,
    auto_install = true,
  },
})
```

Set `vim.b.venue_reader_treesitter = false` for a buffer opt-out, including before
an installation finishes. The predicate and opt-out also gate textobject actions.
There is no built-in file-size threshold. Standard textobjects may parse and
search the whole syntax tree on demand, so disable them for files your policy
considers too large.

Automatic highlighting starts once per loaded FIX-filetype episode. A native
`vim.treesitter.stop()` is not undone by buffer entry, LSP restart or repeated
setup. Returning to FIX after a filetype change, or unloading/reloading the buffer,
begins a new episode. The buffer opt-out persists until you clear it.

An already active external highlighter is left under its existing management.
The adapter tracks whether it started highlighting, without reading Neovim's
internal instance registry. If another component subsequently replaces that
instance with `stop/start`, disabling the adapter or changing filetype can stop
the replacement too. This is an accepted limitation of the lightweight tracking.

## SOH display and selection

With the FIX parser active, the query displays SOH as `|` while preserving the
original bytes. The FIX ftplugin defaults to `conceallevel=2` and
`concealcursor=nc`. Conceal stays active on the cursor line in Normal and
Command-line modes; Insert and Visual modes reveal SOH on that line.

Load the plugin before the buffer's `FileType` event. `setup()` does not reapply
ftplugin defaults to buffers that were already open before plugin loading.

Override these window-local defaults in `after/ftplugin/fix.lua`, or use
`:setlocal` for the current window. For example, to display raw SOH:

```vim
setlocal conceallevel=0
```

The optional nvim-treesitter-textobjects **main** engine handles selection through
these global `<Plug>` targets in Visual and operator-pending mode. No keys are
bound by default; every invocation checks FIX-buffer eligibility.

| Target | Syntax node |
| --- | --- |
| `<Plug>(VenueReaderTag)` | Numeric tag |
| `<Plug>(VenueReaderValue)` | Field value |
| `<Plug>(VenueReaderField)` | Complete tag=value field |
| `<Plug>(VenueReaderMessage)` | Complete message |
| `<Plug>(VenueReaderComment)` | Comment |

```lua
vim.keymap.set({ "x", "o" }, "if", "<Plug>(VenueReaderField)")
vim.keymap.set({ "x", "o" }, "iv", "<Plug>(VenueReaderValue)")
```

The equivalent Lua helper is `require("venue-reader").textobject("field")`, with
`tag`, `value`, `message` and `comment` also accepted. Your textobjects settings
for selection mode, lookahead and surrounding whitespace remain in effect.
`:VenueReader status` reports buffer eligibility and parser/acquisition state;
`:checkhealth venue-reader` reports global dependency state without installing
or parsing.

## Suggested navigation mappings

These buffer-local mappings require nvim-treesitter-textobjects **main** and
work in Normal, Visual and operator-pending modes. Choose different keys if these
already have a useful binding in your setup.

| Node | Next / previous start | Next / previous end |
| --- | --- | --- |
| Field | `]]` / `[[` | `]}` / `[{` |
| Message | `]m` / `[m` | `]M` / `[M` |
| Comment | `]g` / `[g` | `]G` / `[G` |

```lua
-- after/ftplugin/fix.lua
local move = require("nvim-treesitter-textobjects.move")

local function map_motion(key, method, capture, description)
  vim.keymap.set({ "n", "x", "o" }, key, function()
    local state = require("venue-reader").status().treesitter
    if state.eligible and state.parser_available then
      move[method](capture, "textobjects")
    end
  end, { buffer = true, desc = "FIX: " .. description })
end

map_motion("]]", "goto_next_start", "@field", "Next field start")
map_motion("[[", "goto_previous_start", "@field", "Previous field start")
map_motion("]}", "goto_next_end", "@field", "Next field end")
map_motion("[{", "goto_previous_end", "@field", "Previous field end")

map_motion("]m", "goto_next_start", "@message", "Next message start")
map_motion("[m", "goto_previous_start", "@message", "Previous message start")
map_motion("]M", "goto_next_end", "@message", "Next message end")
map_motion("[M", "goto_previous_end", "@message", "Previous message end")

map_motion("]g", "goto_next_start", "@comment", "Next comment start")
map_motion("[g", "goto_previous_start", "@comment", "Previous comment start")
map_motion("]G", "goto_next_end", "@comment", "Next comment end")
map_motion("[G", "goto_previous_end", "@comment", "Previous comment end")
```

For example, `]]` moves to the next field and `d]]` deletes up to its start.
The guard respects the plugin's predicate and buffer opt-out, and skips movement
until a parser is available. These motions can parse/search the whole syntax
tree, so apply your large-file policy. Native LSP document symbols remain
available for navigating the server's message outline.

For the initial LazyVim/native installation, see
[Installation](https://github.com/sergluka/venue-reader.nvim/wiki/Installation).

## In-editor help

Use `:help venue-reader-treesitter` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-treesitter.txt) covers the same topic in Vim help format.
