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
      vim.lsp.config("venue-reader", { settings = { fix = {} } })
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

vim.lsp.config("venue-reader", {
  settings = {
    fix = {
      -- inlayHints = { tagNames = { enabled = false } },
    },
  },
})

require("venue-reader").setup({
  -- server = { update_version = false }, -- Disable automatic server downloads.
})
```

Use `:lua vim.pack.update({ "venue-reader.nvim" })` to update the package.

No other Neovim plugin is required. Server discovery starts when a named FIX
buffer is opened. Built-in help is available with `:help venue-reader`; the
[help reference](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader.txt) covers commands, options and Lua helpers.

Open a named FIX buffer to start the server. Without an explicit command,
omitting `server.update_version` or setting it to `nil` selects `"latest"`.
On a fresh machine the plugin installs the newest stable release within the
supported major. Set the option to `false` to disable automatic downloads
and search PATH before installed managed releases.
An exact pin requires a matching binary. With `"latest"`, an equally new or
newer compatible binary can be reused. Release checks use curl over HTTPS.
The plugin caches the release for the session once its platform archive is listed.
If the archive is missing, the next lookup checks again. If an automatic
`"latest"` lookup, download, verification or installation fails, the plugin can use a
compatible installed server.

Run `:messages` to see the result. An automatic first installation or upgrade
prints the same confirmation as a manual installation:
`venue-reader: Installed server <version> at <path>`. If the update fails, a
warning explains why and identifies the compatible version selected instead.
If no compatible server is available, an error reports the failure and the
server does not start. `:VenueReader status` shows the reason and the selected
executable. A rejected archive never becomes active. An exact pin or manual
install reports a failure if it cannot provide the requested version.

An explicit native LSP `cmd` or `server.cmd` disables automatic installation
and updates. Omit `server.update_version` or set it to `false` when using
either command. Setup rejects an explicit `"latest"` or exact version alongside
a command.

The manual command always targets the managed directory and leaves the
configured version and running clients in place. Its optional argument accepts
`latest` (the default) or an exact stable version in the supported major.
Browse the [server releases](https://github.com/sergluka/venue-reader/releases)
and omit the tag's `v` prefix, for example `:VenueReader install server 0.4.0`.
Older versions remain installed. To roll back, pin a retained version in your config.
Reapply `setup()` with the new options and run `:VenueReader restart`, or
reopen Neovim to load the saved config.

Managed archives are verified before extraction under
`stdpath("data")/venue-reader/<version>/<target>/`. The bundled release uses
its manifest SHA-256. For other versions the installer obtains the asset digest
from the project's GitHub release API over HTTPS.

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
