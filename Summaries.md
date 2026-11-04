# Message summaries

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

The server generates the same summary text/details for each channel; the mode
changes placement and styling. One summary backend is active at a time.

| Mode | Display | Styling and limits |
| --- | --- | --- |
| `front` (default) | Inline before the raw message | `VenueReaderSummary`; native inlay request range limit |
| `above` | Virtual line above the raw message | Same content and custom highlight as front |
| `codelens` | Native CodeLens above the message | Native `LspCodeLens` styling and document cap |
| `off` | No summary | Native fields and other features remain available |

```vim
VenueReader summary above
VenueReader summary codelens
VenueReader summary off
```

```lua
require("venue-reader").summary("front")
```

Custom modes use one configurable summary highlight. Server label parts/padding
are preserved, without inferred route or main/detail colours. Above separates
summaries from raw fields but consumes vertical space; front shifts raw text
horizontally. Neither changes buffer bytes or copied text. CodeLens uses Neovim's
renderer; custom highlight/placement settings do not apply to it.

Neovim sends requests and handles refresh, field hints and semantic highlighting.
The plugin intercepts only its client's summary hints (`data.kind = "summary"`)
and draws them with owned extmarks. It does not split ranges, raise limits, scan
FIX messages or schedule viewport requests. Display metadata comes in the initial
inlay response, with no per-message metadata requests.

Selecting front/above enables native inlay hints on attached FIX buffers. This
native gate is buffer-wide, so other clients' field hints also become enabled and
continue to render natively. An explicit native disable is respected until the
next managed attachment (including rename/restart) or explicit mode activation:

```lua
vim.lsp.inlay_hint.enable(false, { bufnr = 0 })
```

CodeLens mode opts into native CodeLens. Native disable is reported without an
automatic fallback. Mode changes set `fix.messageSummary.channels.inlayHints`
and `codeLens`; contradictory explicit setup values are rejected. Project/modeline
settings keep their higher priority. Status/health report effective conflicts and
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
