# Using the plugin

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

## First use

Open a `*.fix` file, or use `:set ft=fix`. A buffer must have an explicit name;
`:file /path/log.fix` assigns one without saving, and `:saveas` also works.
Renaming closes the old server document before opening the new one. By default,
the root is the nearest parent containing `.venue-reader.toml`, otherwise the
file's directory. Native `root_dir` can supply another rule. Buffers in the same managed session share a client.

- `:VenueReader start` delegates to `:lsp enable venue_reader`.
- `:VenueReader stop` delegates to `:lsp stop venue_reader`.
- `:VenueReader restart` delegates to native restart (or enable when no client
  is running), using the configured native transport or server discovery.
- `:VenueReader summary front|above|hidden|codelens|off` selects the session summary mode.
- `:VenueReader status` shows session, binary, version, acquisition and failure state.
- `:VenueReader install server` explicitly retries discovery/installation.
- `:VenueReader install grammar` retries optional FIX parser acquisition.
- `:checkhealth venue-reader` reports version requirements and current state.

Equivalent Lua functions are `start`, `stop`, `restart`, `status`,
`install("server" | "grammar")` and `summary(mode)`. `install()` defaults to server.
The helpers use native command scope: they target all clients named
`venue_reader`, including different roots. Native restart preserves attached
buffers. Stop terminates current clients; use `:lsp disable venue_reader` to
prevent future automatic attachment, and `:lsp enable venue_reader` to resume.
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

## In-editor help

Use `:help venue-reader` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt) covers the same topic in Vim help format.
