# Configuration

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

The plugin has a small set of adapter options. Protocol analysis, dictionaries
and rendering settings are supplied by the server.

## Defaults

```lua
require("venue-reader").setup({
  server = { auto_install = true },
  summary = { mode = "front", semantic_highlighting = true },
  commands = { timeout_ms = 5000 },
  treesitter = { enabled = true, auto_install = true },
  settings = { fix = {} },
})
```

## Existing server or offline use

```lua
require("venue-reader").setup({
  server = {
    cmd = { "/absolute/path/to/venue-reader", "--stdio" },
    auto_install = false,
  },
  summary = { mode = "front", semantic_highlighting = true },
  commands = { timeout_ms = 5000 },
  treesitter = { enabled = false },
  settings = { fix = {} },
})
```

`server.cmd` is an argv list, without shell parsing. Its executable must support
`--version`. This example disables optional Tree-sitter; LSP features remain
available. Omit that option to allow compatible parser reuse and automatic grammar
installation when its optional manager is available. Repeated setup is safe;
settings update live, while executable changes require `:VenueReader restart`.
Server settings retain project/modeline precedence. Empty `settings.fix` is sent
as a JSON object. See the server's
[configuration reference](https://github.com/sergluka/venue-reader/wiki/Configuration-Reference)
for settings passed through `settings.fix`.

## Choosing adapter behavior

- [Summary modes](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
  explain placement, native enable gates, channel conflicts and processing caps.
- [Highlights](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights)
  cover native field hints and semantic styling.
- [Tree-sitter](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter)
  explains parser reuse, installation, buffer opt-out and a large-file predicate.
- [Commands](https://github.com/sergluka/venue-reader.nvim/wiki/Commands)
  describe command deadlines and cancellation.

Settings under `settings.fix` configure the server session. See the server's
[configuration sources](https://github.com/sergluka/venue-reader/wiki/Configuration)
for personal, LSP, project and modeline precedence. This wiki does not maintain
a second copy of the server's complete option reference.

## In-editor help

Use `:help venue-reader-setup` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-setup.txt) covers the same topic in Vim help format.

The adapter requires the compatible server series declared in its central release
manifest. Structured-summary development currently requires an explicit compatible
local build through `server.cmd`; automatic installation reports an incompatible
pin until a corresponding server release is published and pinned.
