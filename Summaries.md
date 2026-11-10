# Message summaries

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

The server generates the same summary text/details for each channel; the mode
changes placement and styling. One summary backend is active at a time.

| Mode | Display | Styling and limits |
| --- | --- | --- |
| `front` (default) | Inline before the raw message | `VenueReaderSummary`; native inlay request range limit |
| `above` | Virtual line above the raw message | Same content and custom highlight as front |
| `codelens` | Native CodeLens above the message | Native `LspCodeLens` styling and document cap |
| `hidden` | No summary annotation; cached text/chunks for external UI | Native inlay request range limit |
| `off` | No summary | Native fields and other features remain available |

```vim
VenueReader summary above
VenueReader summary codelens
VenueReader summary off
```

```lua
require("venue-reader").summary("front")
```

Front and above use server-provided semantic parts with `VenueReaderSummary`
as the base group. Type/modifier groups follow source semantic highlighting,
so backgrounds from the base remain unless a more specific group overrides them.
Above separates summaries from raw fields but consumes vertical space; front
shifts raw text horizontally. Neither changes buffer bytes or copied text.
CodeLens inherits the server's plain text and Neovim's renderer and is useful
in editors where virtual-line placement is limited.

```lua
require("venue-reader").setup({
  summary = { mode = "front", semantic_highlighting = true },
})
```

Set `semantic_highlighting = false` for base styling only; source semantic
highlighting is unaffected. `@lsp.type.flag.fix` defaults to `DiagnosticWarn`.
Peer modifiers assign consistent colors to SenderCompID(49)/TargetCompID(56)
within a lexicographically ordered pair, without identifying a local endpoint.

## External winbar/statusline components

`hidden` requests summaries and caches them without drawing annotations. Front
and above also expose the cache. CodeLens and off return empty accessor output.
The plugin leaves winbar ownership to your UI configuration:

```lua
local reader = require("venue-reader")
local plain = reader.current_summary()
local chunks = reader.current_summary({ format = "chunks", winid = 0 })
local statusline = reader.current_summary({ format = "statusline", winid = 0 })
```

Text is the default; chunks are native virtual-text text/highlight pairs.
Statusline output escapes literal percent signs and ends with a highlight reset.
Use the returned statusline string from your statusline/winbar component. Reads
look up the cursor row in the accepted response cache and send no LSP requests.
Unavailable data returns an empty string (or empty chunks). Edits, mode changes,
configuration changes, rename and detach invalidate stale data.

Neovim sends requests and handles refresh, field hints and semantic highlighting.
The plugin intercepts only its client's summary hints (`data.kind = "summary"`)
and draws them with owned extmarks. It does not split ranges, raise limits, scan
FIX messages or schedule viewport requests. Display metadata comes in the initial
inlay response, with no per-message metadata requests.

Selecting front/above/hidden enables native inlay hints on attached FIX buffers. This
native gate is buffer-wide, so other clients' field hints also become enabled and
continue to render natively. An explicit native disable is respected until the
next managed attachment (including rename/restart) or explicit mode activation:

```lua
vim.lsp.inlay_hint.enable(false, { bufnr = 0 })
```

CodeLens mode opts into native CodeLens. Native disable is reported without an
automatic fallback. Mode changes set `fix.messageSummary.channels.inlayHints`,
`codeLens`, and `semanticTokens`. These mode values replace channel values from
`vim.lsp.config` or live client edits at each client start and each mode change. Project/modeline
settings keep their higher priority. Suppressed semantic metadata retains base-styled
text and is reported in status. Status/health report effective conflicts and
sources rather than overriding them. After correcting a blocking override, select
the desired mode again to reactivate its backend. A coalesced document configuration lookup
uses `fix.describeOverrides`; no request is made per summary/message.

Native inlay requests currently cover the whole buffer in tested Neovim0.12.5.
When the document exceeds effective `limits.rangeLines` (2000 by default), the
server returns no inlay hints: both custom summaries and field hints can be absent.
Native CodeLens has its own `limits.codeLensLines` (20000 by default). Status/health
show effective limits and document size; until configuration is ready they report
pending. There is no cap increase, range splitting or automatic mode fallback.

Editing hides old custom summaries until a current response arrives. Tailing a
log can therefore briefly hide summaries on each append. Initial native LSP
requests may report that document configuration is not ready; subsequent native
server refresh supplies current data. The plugin adds no retry loop.

For native field hints and semantic source colors, see
[Highlights](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights).
For absent summaries, use
[Troubleshooting](https://github.com/sergluka/venue-reader.nvim/wiki/Troubleshooting).

## In-editor help

Use `:help venue-reader-modes` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-annotations.txt) covers the same topic in Vim help format.
