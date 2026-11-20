# Configuration

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Server settings belong to Neovim's native LSP configuration. The plugin owns
server acquisition, summary placement, command deadlines and optional syntax.

When upgrading from `venue_reader`, use `venue-reader` in `vim.lsp.config`,
`vim.lsp.enable`, client-name filters and `:lsp` commands. Rename any
`lsp/venue_reader.lua` or `after/lsp/venue_reader.lua` file to
`venue-reader.lua` in the same directory.

## Native settings and adapter options

```lua
vim.lsp.config("venue-reader", {
  settings = { fix = {
    inlayHints = {
      tagNames = { enabled = true },
      enumValues = { enabled = true },
    },
  } },
})
require("venue-reader").setup({
  summary = { mode = "front", semantic_highlighting = true },
  commands = { timeout_ms = 5000 },
  treesitter = { enabled = true, auto_install = true },
})
```

The setup values above are the adapter defaults. Native server settings preserve
project/modeline precedence; empty `settings.fix` is sent as a JSON object. See
the server's [configuration reference](https://github.com/sergluka/venue-reader/wiki/Configuration-Reference)
and [configuration sources](https://github.com/sergluka/venue-reader/wiki/Configuration).
This wiki does not maintain another server-settings schema.

## Server updates

| `server.update_version` | Without an explicit command | With `server.cmd` or native LSP `cmd` |
| --- | --- | --- |
| Omitted or `nil` | Follow the latest stable release in the supported major. | Use the supplied command without automatic downloads. |
| `false` | Reuse an installed compatible server without automatic downloads. | Use the supplied command without automatic downloads. |
| `"latest"` | Follow the latest stable release in the supported major. | Setup error. |
| Exact stable version in the supported major, such as `"0.4.0"` | Use only that version and install it if necessary. | Setup error. |

Choose a stable tag from the [server releases](https://github.com/sergluka/venue-reader/releases).
Use three decimal components without leading zeros, a `v` prefix or a prerelease suffix.
For a tag such as `v0.4.0`, set `server.update_version = "0.4.0"`.
Tree-sitter keeps its separate `treesitter.auto_install` setting.

## Existing server or offline use

```lua
require("venue-reader").setup({
  server = {
    cmd = { "/absolute/path/to/venue-reader", "--stdio" },
    update_version = false,
  },
  treesitter = { enabled = false },
})
```

An explicit `server.cmd` or native LSP `cmd` selects a user-owned server and
disables automatic installation and updates. With either command,
`server.update_version` can be omitted, `nil`, or `false`. An explicit
`"latest"` or exact version with either command raises an error during setup.
`:VenueReader install server [version]` remains available to install a
separate managed copy.

`server.cmd` is an argv list whose executable must support `--version`.
The example also disables optional syntax. Use `:VenueReader restart` after
replacing an external binary.

Neovim uses the native `cmd` when both it and `server.cmd` are configured.
The native command may be an argv list or a transport function:

```lua
vim.lsp.config("venue-reader", {
  cmd = { "/absolute/path/to/venue-reader", "--stdio" },
})
require("venue-reader").setup()
```

For native commands, status/health reports an externally configured transport,
the argv when available, and the version reported at initialization. A function
transport is identified as a function, without inventing an executable path.
Missing, malformed or incompatible server versions stop that client with an
error. The adapter does not run `--version` against native transport wrappers.

## Registration order and callbacks

Register native structural fields (`cmd`, `root_dir`, callbacks and handlers)
before setup. Settings may also be registered after setup, provided this happens
before a client starts. With lazy.nvim, use the explicit `config` function in
[Installation](https://github.com/sergluka/venue-reader.nvim/wiki/Installation).

The adapter merges defaults with native configuration, preserving user
capabilities, unrelated handlers and `on_attach`. It runs user `before_init`
before preparing settings and user `on_init` before the final summary-key
reconciliation. Exit cleanup and user `on_exit` run once; repeated setup does not
stack wrappers. The `workspace/configuration` and `textDocument/inlayHint`
handlers are required adapter hooks and cannot be replaced. Structural
replacement after setup is unsupported.

Without a native root override, the root is the nearest `.venue-reader.toml`
directory, otherwise the file's directory (cwd for a command-only session).
Like any native root function, this default takes precedence over `root_markers`;
supply `root_dir` to choose a different rule. A custom root resolver that never
calls its continuation prevents attachment. Command-only operations instead
report a timeout after `commands.timeout_ms`.

## Summary ownership and live changes

The adapter changes only `messageSummary.channels.inlayHints`,
`messageSummary.channels.codeLens` and `messageSummary.semanticTokens` in each
client's settings. It leaves registered native settings and unrelated client
settings intact. The selected mode writes its channel values at each client start
and each mode change, replacing values from `vim.lsp.config` or live client edits.
Project/modeline conflicts
are reported with their sources and retain their precedence.

Changing registered settings affects future clients. Use `:VenueReader restart`
to apply them to a new client. For a live change, mutate the existing client's
settings table and notify the server, preserving its managed summary keys:

```lua
for _, client in ipairs(vim.lsp.get_clients({ name = "venue-reader" })) do
  client.settings.fix.hover = { enabled = false }
  client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end
```

This changes only running clients. Register the same setting through
`vim.lsp.config` if it should also apply after restart. Repeated plugin setup
updates adapter options, including summary keys on initialized, initializing and
command-only clients; it does not restore an entire server-settings table.

## Choosing adapter behavior

- [Summary modes](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
  explain placement, native enable gates, channel conflicts and processing caps.
- [Highlights](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights)
  covers native field hints and semantic styling.
- [Tree-sitter](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter)
  explains parser reuse, installation, buffer opt-out and large-file policy.
- [Commands](https://github.com/sergluka/venue-reader.nvim/wiki/Commands)
  describes command deadlines and cancellation.

## In-editor help

Use `:help venue-reader-setup` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-setup.txt)
covers the same topic in Vim help format.

The compatible server series is declared in the central release manifest.
