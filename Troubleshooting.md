# Troubleshooting

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Start with these commands:

```vim
VenueReader status
checkhealth venue-reader
```

Status describes the current buffer/session and acquisition state. Health checks
requirements and global state without installing a parser or parsing a buffer.

## Plugin disabled because another FIX plugin loaded first

fix.nvim and venue-reader.nvim share a load marker. The first plugin to load
wins; the second warns once and skips initialization. A blocked `setup()` does
nothing. Disable the unwanted plugin in your plugin manager and restart Neovim.
The guard leaves runtimepath entries in place, so installed Tree-sitter query
files can still be discovered. It does not detect other FIX plugins or LSP
clients configured independently.

## No LSP attachment

Confirm `:set filetype?` reports `fix`. Use a normal buffer with an explicit
name; `:file /path/log.fix` names a buffer without writing it. Use
`:lsp enable venue-reader` if automatic attachment was disabled. Inspect status
for the selected executable and any acquisition error. If an explicit `server.cmd`
or native LSP `cmd` fails, correct its executable path or transport and ensure
that it reports a stable version in the supported major. A managed installation
does not replace the configured command.

If the managed binary is missing, run `:VenueReader install server` (supply
the exact version if pinned), followed by `:VenueReader restart`. See
[Installation](https://github.com/sergluka/venue-reader.nvim/wiki/Installation)
for discovery and manual executable configuration.

If status identifies a damaged managed binary, move its platform directory
aside and run `:VenueReader install server <version>` again. To return to a
retained working version, save that version as `server.update_version` in your
config. Reapply `setup()` with the new options and run `:VenueReader restart`,
or reopen Neovim to load the saved config.

Buffers share a native client when they belong to the same managed session.
Lifecycle helpers act on clients named `venue-reader` across roots. A crash is
reported by Neovim; there is no separate plugin recovery loop.

## Native code-action limitations

An action requested for the initial state of a document can apply stale edits
if the buffer changes before selection. This can insert incorrect text. If the
buffer changes while the action menu is open, dismiss it and request actions
again. This Neovim limitation was reproduced on **0.12.2 and 0.12.5**.

## No message summaries or field hints

Inspect the selected summary mode, native inlay/CodeLens gate, effective channel
settings and document size in status/health. Project/modeline configuration takes
priority over session values. Correct a blocking override, then select the mode
again. Disabling native rendering does not automatically choose another backend.

Server processing caps can intentionally omit hints. The plugin does not split
requests, raise caps or parse omitted messages in Lua. See
[summary limits](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
and [field hints](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights).

## Configuration is not ready

Initial native requests can report that document configuration is not ready.
Later native server refresh supplies current annotations. Explicit commands
report readiness errors without polling; invoke the command again after
configuration completes.

## No optional syntax or textobjects

Inspect grammar state, manager load order and CLI/compiler requirements.
After correcting the cause, use `:VenueReader install grammar`. Automatic
failure is not retried on each buffer event. An incompatible loaded parser or
an incomplete manager installation can require manual repair and a Neovim
restart; retry does not force an overwrite.

Ensure the buffer's Tree-sitter predicate and opt-out permit the action.
Textobjects require `nvim-treesitter-textobjects` main. Invalid textobject
queries do not disable otherwise valid base highlighting. A missing manager,
parser, network or build tool does not prevent LSP operation. See
[Tree-sitter](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter).

## SOH is still visible

Conceal is a window option. The adapter preserves your window settings. With
`conceallevel=0`, SOH remains unconcealed; `concealcursor` controls display on the
cursor line. See the
[conceal example](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter#soh-display-and-selection).

## Decoded yank did not change a register

Wait for a named FIX buffer's native attachment and ready configuration. Review
server limits and command errors. A changed document/context, changed internal
target register or a newer yank can invalidate a pending operation. Errors,
malformed responses and all-empty decoded output preserve registers before
commit. See the [register and selection rules](https://github.com/sergluka/venue-reader.nvim/wiki/Commands).

For clipboard output, inspect Neovim's native clipboard provider. A provider
write can partially succeed or emit a warning. An exact clipboard-only write
uses `:VenueReader yank +` or an explicit Lua register argument.

## Server data or configuration issues

Use the server's
[troubleshooting guide](https://github.com/sergluka/venue-reader/wiki/Troubleshooting)
for dictionary resolution, input formats, diagnostics and generic LSP behavior.
Use its [settings reference](https://github.com/sergluka/venue-reader/wiki/Configuration-Reference)
for settings registered through `vim.lsp.config("venue-reader", { settings = ... })`.

## In-editor help

Use `:help venue-reader-troubleshooting` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt) covers the same topic in Vim help format.
