# Installation

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Choose one installation method.

## LazyVim

Create `lua/plugins/venue-reader.lua` in your Neovim configuration directory.
LazyVim loads this spec automatically; register native settings before setup:

```lua
-- lua/plugins/venue-reader.lua
return {
  {
    "sergluka/venue-reader.nvim",
    dependencies = { -- optional
      { "nvim-treesitter/nvim-treesitter", branch = "main" },
      { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
    },
    opts = {}, -- adapter options
    config = function(_, opts)
      vim.lsp.config("venue_reader", { settings = { fix = {} } })
      require("venue-reader").setup(opts)
    end,
  },
}
```

The optional dependencies use Tree-sitter `main` APIs; ensure your LazyVim
configuration uses those APIs. The inner spec also works in a standalone
lazy.nvim configuration.

## Native Neovim package manager

Add this to `init.lua` to install through the built-in `vim.pack` manager:

```lua
-- init.lua
vim.pack.add({
  {
    src = "https://github.com/sergluka/venue-reader.nvim",
  },
})
require("venue-reader").setup()
```

Use `:lua vim.pack.update({ "venue-reader.nvim" })` to update the package.

No other Neovim plugin is required. Server discovery starts when a named FIX
buffer is opened. Built-in help is available with `:help venue-reader`; the
[help reference](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt) covers commands, options and Lua helpers.

An explicit native `cmd` bypasses discovery; its reported server version must
match the compatible series. Otherwise discovery reuses a compatible
`server.cmd`, PATH executable or managed
installation, in that order. Stable patch releases in the same major/minor series
as the [pinned server](https://github.com/sergluka/venue-reader.nvim/blob/master/lua/venue-reader/release.json) are accepted.
An invalid explicit command produces an error; it is never silently replaced.
If none is found, the plugin asynchronously installs that pinned release under
`stdpath("data")/venue-reader/`, verifying SHA-256 before extraction. Compatible
installations are reused without automatic upgrades or PATH changes.

Automatic installation uses curl, tar and sha256sum on Linux; curl, tar and
shasum on macOS; curl.exe, tar.exe and certutil.exe on Windows. Missing tools or
unsupported targets report a manual installation path. Linux automatic artifacts
require x86_64/glibc >=2.35. macOS x86_64/aarch64 and Windows x86_64 artifacts are
listed in the manifest; native validation there remains outstanding.

## Next steps

Open a named FIX buffer and follow [first use](https://github.com/sergluka/venue-reader.nvim/wiki/Usage).
Read [configuration](https://github.com/sergluka/venue-reader.nvim/wiki/Configuration)
for a local binary, offline use, and server settings. Tree-sitter installation
and its tool requirements are described under
[optional syntax](https://github.com/sergluka/venue-reader.nvim/wiki/Tree-sitter).

## In-editor help

Use `:help venue-reader-setup` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-setup.txt) covers the same topic in Vim help format.
