# venue-reader.nvim documentation

venue-reader.nvim is an optional adapter for the Venue Reader language server.
It adds server acquisition, summary placement, decoded yank and small helpers.
Neovim's native LSP client owns standard LSP features and requests. Protocol
analysis and dictionary data stay in the server.

Start with the [plugin README](https://github.com/sergluka/venue-reader.nvim/blob/master/README.md)
for installation and first use. These pages describe the current implementation.
The language server also works without this plugin.

## Local wiki and publication

The plugin repository is private. This wiki is prepared in the sibling local
`venue-reader.nvim.wiki` checkout; GitHub wiki publication is deferred until the
project is public. Links to this plugin's GitHub wiki pages are future publication
addresses. Until then, open the corresponding Markdown files in this checkout.
Bundled `:help venue-reader` is available offline after installing the plugin.

## Find what you need

**Getting started**

- [Installation](https://github.com/sergluka/venue-reader.nvim/wiki/Installation)
- [Using the plugin](https://github.com/sergluka/venue-reader.nvim/wiki/Usage)

**Configuration and reference**

- [Configuration](https://github.com/sergluka/venue-reader.nvim/wiki/Configuration)
- [Decoded yank and commands](https://github.com/sergluka/venue-reader.nvim/wiki/Commands)
- [Message summaries](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
- [Field hints and colors](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights)
- [Tree-sitter and navigation](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter)

**Help and contribution**

- [Troubleshooting](https://github.com/sergluka/venue-reader.nvim/wiki/Troubleshooting)
- [Development and checks](https://github.com/sergluka/venue-reader.nvim/wiki/Contributing)

## Choose a starting point

- First use: [install](https://github.com/sergluka/venue-reader.nvim/wiki/Installation),
  then [open a named FIX buffer](https://github.com/sergluka/venue-reader.nvim/wiki/Usage).
- Change adapter behavior: use [configuration](https://github.com/sergluka/venue-reader.nvim/wiki/Configuration).
- Copy decoded fields: read [commands and registers](https://github.com/sergluka/venue-reader.nvim/wiki/Commands).
- Change placement or appearance: read [summaries](https://github.com/sergluka/venue-reader.nvim/wiki/Summaries)
  and [highlights](https://github.com/sergluka/venue-reader.nvim/wiki/Highlights).
- Add syntax or motions: use [Tree-sitter](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter).
- Missing output: start with [troubleshooting](https://github.com/sergluka/venue-reader.nvim/wiki/Troubleshooting).

## Native help and server reference

Inside Neovim, use `:help venue-reader`. Its linked topic files cover setup,
commands, annotations, syntax/navigation and development. The
[native help index](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt)
links those pages and adapts examples to Vim help's plain-text format.

Shared server options, dictionaries and LSP contracts are documented in the
[server wiki](https://github.com/sergluka/venue-reader/wiki/Home).
