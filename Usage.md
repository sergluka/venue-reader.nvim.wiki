# Using the plugin

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

## First use

Open a `*.fix` file, or use `:set ft=fix`. A buffer must have an explicit name;
`:file /path/log.fix` assigns one without saving, and `:saveas` also works.
Renaming closes the old server document before opening the new one. By default,
the root is the nearest parent containing `.venue-reader.toml`, otherwise the
file's directory. Native `root_dir` can supply another rule. Buffers in the same managed session share a client.

- `:VenueReader start` delegates to `:lsp enable venue-reader`.
- `:VenueReader stop` delegates to `:lsp stop venue-reader`.
- `:VenueReader restart` delegates to native restart (or enable when no client
  is running), using the configured native transport or server discovery.
- `:VenueReader summary front|above|hidden|codelens|off` selects the session summary mode.
- `:VenueReader status` shows session, binary, version, acquisition and failure state.
- `:VenueReader install server [version]` installs a managed release once. Omit the version for the latest compatible stable release.
- `:VenueReader install grammar` retries optional FIX parser acquisition.
- `:checkhealth venue-reader` reports version requirements and current state.

Equivalent Lua functions are `start`, `stop`, `restart`, `status`,
`install("server", version)`, `install("grammar")` and `summary(mode)`.
`install()` selects the latest compatible server. For a one-time pin use, for
example, `install("server", "0.4.0")`.
The helpers use native command scope: they target all clients named
`venue-reader`, including different roots. Native restart preserves attached
buffers. Stop terminates current clients; use `:lsp disable venue-reader` to
prevent future automatic attachment, and `:lsp enable venue-reader` to resume.
After a crash, native Neovim reports the exit; enable attaches eligible buffers
again. There is no separate plugin suppression or automatic recovery loop.
Other clients' diagnostics/providers are preserved. No default mappings are added.

## Native LSP features

Use Neovim's built-in LSP functions for hover, diagnostics, code actions,
document links, selection ranges and document symbols. For example:

```lua
vim.lsp.buf.hover()
vim.lsp.buf.document_symbol()
vim.lsp.buf.code_action()
```

The symbol outline navigates the server's message/field/group hierarchy. It does
not need a Tree-sitter parser or an additional file-tree UI. See the server's
[inspection guide](https://github.com/sergluka/venue-reader/wiki/Inspecting-Logs)
for supported log formats and the information provided by each LSP feature.

The plugin adds [decoded yank and server command helpers](https://github.com/sergluka/venue-reader.nvim/wiki/Commands),
[custom summary placement](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
and [optional syntax/textobjects](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter).
These helpers preserve native LSP ownership of requests and refreshes.

## Why a custom symbol picker?

With optional Snacks, `:VenueReader symbols` lets you browse and search FIX
messages, groups, and fields in a tree while the list is still loading.

We chose Snacks over Telescope because Telescope's built-in document-symbol
picker shows a flat list rather than a tree. Snacks preserves the visible
hierarchy of messages, repeating groups, and fields, making their relationships
easier to follow.

The built-in `Snacks.picker.lsp_symbols()` in the Snacks version used by this
plugin waits for the complete server response. On large logs, that means waiting
to navigate even when the server has already found useful results. Our custom
picker uses the same Snacks interface but displays results as they arrive,
keeping your search and selection as the list grows.

This relies on standard LSP partial results for document symbols. Native support
in Snacks is tracked in [Snacks #2993: support streaming LSP document symbols](https://github.com/folke/snacks.nvim/issues/2993).
Once Snacks implements that support, the custom picker can be replaced by the
built-in one.

Snacks is optional. Set `symbols.enabled = false` in the plugin setup to disable
this picker; native `vim.lsp.buf.document_symbol()` remains available without it.

## Optional symbol keybinding

With Snacks installed and the picker enabled, use `<localleader><localleader>`
to open the symbol tree in FIX buffers:

```lua
-- ~/.config/nvim/ftplugin/fix.lua
vim.keymap.set("n", "<localleader><localleader>", "<cmd>VenueReader symbols<cr>", {
  buffer = true,
  desc = "Venue Reader symbols",
})
```

`<localleader>` uses `vim.g.maplocalleader`; when it is `,`, press `,,`.
The plugin does not install this mapping automatically.

## In-editor help

Use `:help venue-reader` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt) covers the same topic in Vim help format.
