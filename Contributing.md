# Development and checks

[Home](https://github.com/sergluka/venue-reader.nvim/wiki/Home)

Keep the adapter thin. Use native Neovim LSP functions for behavior Neovim
already supplies, and keep protocol analysis in the server. Use synthetic FIX
examples built from public specifications. Documentation must describe current,
completed behavior.

## Interactive feature worktrees

No particular directory layout is required. Keep the plugin and server checkouts
wherever you prefer. From the plugin checkout you want to test, specify the server
source directory:

```sh
make dev SERVER_DIR=/absolute/path/to/server-checkout
```

For supported layouts, the launcher can find the server automatically:

```sh
make dev
```

It looks for `venue-reader` next to the plugin checkout, then next to the plugin's
primary checkout. Matching branch names are not required; detached HEAD works too.

The maintainer's personal `repos/` and `workspaces/<task>/` layout also has an
automatic lookup rule: use the feature's server when present, otherwise
`repos/venue-reader`. The working directory selects the feature when inside
`workspaces/<task>/`; otherwise the plugin checkout selects it. This is an optional
convenience, not a required project structure. `SERVER_DIR` always takes precedence.
A selected path that exists but lacks a readable `Cargo.toml` fails without falling
back to another checkout.

The launcher builds that server in Cargo's dev profile and loads the plugin from
its own checkout. It reads the binary path from Cargo's compiler-artifact output,
including custom `CARGO_TARGET_DIR` locations. A failed build stops startup.

The launcher sources your normal `init.lua` or `init.vim`, keeping your usual
plugins, options and Tree-sitter settings. Git, Cargo and the Rust toolchain are
required; Cargo can fetch missing dependencies. Test dependencies are not needed.

Open a log with `:edit`, or supply file arguments directly:

```sh
nvim -u /absolute/path/to/plugin-worktree/scripts/dev.lua log.fix
```

Use `SERVER_DIR` (or `VENUE_READER_DEV_SERVER_DIR` for direct startup) to
select any server checkout without editing config or release pins. The server still needs to be compatible with the selected
plugin. Server project/modeline settings remain active. Restart to rebuild the
server and reload plugin changes. `make dev NVIM=/path/to/nvim` selects Neovim.
See `:help venue-reader-dev-launcher` for the offline reference.

### One-time configuration hooks

Before loading your init, the launcher sets `VENUE_READER_DEV_PLUGIN_DIR` and
`VENUE_READER_DEV_SERVER`. Add these optional overrides to your existing plugin
spec, retaining your regular paths as fallbacks. For lazy.nvim:

```lua
{
  "sergluka/venue-reader.nvim",
  dir = vim.env.VENUE_READER_DEV_PLUGIN_DIR or "/path/to/normal/plugin",
  opts = {
    server = {
      cmd = { vim.env.VENUE_READER_DEV_SERVER or "/path/to/normal/server", "--stdio" },
    },
  },
  config = function(_, opts)
    vim.lsp.config("venue-reader", { settings = { fix = {} } })
    require("venue-reader").setup(opts)
  end,
}
```

Keep your other options. Normal startup uses the fallback paths because the
overrides exist only in the development Neovim process. The launcher does not
patch Lazy internals or call plugin setup separately from your configuration.

## Test setup

The headless tests use [mini.test](https://github.com/nvim-mini/mini.test) and
Neovim's built-in LSP client, including the plugin lifecycle.
The real-server suite checks a named, unsaved FIX buffer against the published
Venue Reader binary. The transport suite controls responses explicitly to test
ordering, cancellation, startup failure and server exit.

Use Neovim 0.12+, Make, Git, StyLua and Luacheck. Preparing the parser also needs
the Tree-sitter CLI and a C compiler. Preparation uses `curl` and `tar`
(`unzip` for Windows archives). Tested tool versions and pinned server release
identifiers are recorded in [tests/dependencies.json](https://github.com/sergluka/venue-reader.nvim/blob/master/tests/dependencies.json) and
[lua/venue-reader/release.json](https://github.com/sergluka/venue-reader.nvim/blob/master/lua/venue-reader/release.json); the grammar pin is
in [lua/venue-reader/grammar.json](https://github.com/sergluka/venue-reader.nvim/blob/master/lua/venue-reader/grammar.json).
Python is not required. mini.test is a development-only dependency; its exact
revision is recorded in the test dependency manifest.

From this repository, prepare the test dependencies and pinned server once:

```sh
make prepare
```

Preparation clones pinned mini.test, nvim-treesitter, textobjects and grammar
sources into `.test-deps/`, then builds an isolated FIX parser from the generated
C sources. It records the grammar revision, CLI version and parser checksum.
It also selects a platform archive for the pinned server release, verifies its
SHA-256 and stores the binary and notices in the ignored `.test-deps/` directory.
It does not change PATH. Once test dependencies are prepared, supply a release archive
to prepare the server without downloading:

```sh
make prepare ARCHIVE=/path/to/venue-reader-x86_64-unknown-linux-gnu.tar.gz
```

After preparation, checks and tests run without network access:

```sh
make lint
make test
make test SUITE=real_server
make test SUITE=transport
make test SUITE=dependencies
make test SUITE=lifecycle
make test SUITE=installation
make test SUITE=summaries
make test SUITE=highlights
make test SUITE=selection
make test SUITE=commands
make test SUITE=yank
make test SUITE=commands_server
make test SUITE=treesitter
make test SUITE=acceptance
```

`transport`, `dependencies`, `selection`, `commands` and `yank` need no server
binary; `make prepare-tests` prepares the framework, optional plugin checkouts
and compiled parser without the server. The installation suite needs the prepared
Linux release archive for its offline fixtures. Normal tests verify dependency
revisions and parser integrity; they never download or compile.
Tests isolate Neovim configuration, data, state and working directory in a
temporary directory. mini.test runs the cases, reports results and returns a
nonzero exit status on failure. Its finalizers clean up clients and buffers.
The startup-failure case
intentionally produces a server-exit warning with code 7.

For local server development, pass an explicit override:

```sh
make test SUITE=real_server SERVER=/absolute/path/to/venue-reader
```

The default test run includes `commands_server`, checking decoded yank and
server command helpers against the pinned published release. It can also run
alone without a local binary override:

```sh
make test SUITE=commands_server
```

The runner labels overrides separately; their results are not release-artifact
evidence. `make test NVIM=/path/to/nvim` selects another Neovim executable. The prepared
release archive and extracted binary are rechecked before release tests.

A separate opt-in smoke downloads and builds the grammar in isolated XDG
directories, using only the prepared manager and a supplied lazy.nvim checkout:

```sh
make smoke-grammar LAZY=/absolute/path/to/lazy.nvim
```

It checks dependency load order and explicit retry after late manager loading,
with a separate timeout. Evidence is saved in `.test-deps/grammar-smoke.json`.
It does not load personal configuration or modify personal parsers.

Format changed files with `make format`. The Makefile only coordinates standard
commands; tests can also be launched directly:

```sh
nvim --headless -u NONE -i NONE -l scripts/test.lua transport
nvim --headless -u NONE -i NONE -l scripts/prepare.lua /path/to/release-archive.tar.gz
```

Local validation covers Linux x86_64 with Neovim 0.12.0 and 0.12.5. The manifest
also identifies macOS and Windows artifacts; native tests on those platforms
remain outstanding. See [integration acceptance](https://github.com/sergluka/venue-reader.nvim/blob/master/tests/ACCEPTANCE.md) for
commands and explicitly unexecuted platform placeholders.

## Documentation maintenance

The README covers first use. The wiki holds detailed browser reference.
The split `doc/venue-reader*.txt` files provide the same topics in native help,
using tags and plain-text examples instead of Markdown links and images.

From the plugin wiki checkout, run:

```sh
nvim --headless -u NONE -i NONE -l tools/check_docs.lua
python3 -m unittest discover -s tools
```

Adjacent checkouts work automatically. To select a checkout explicitly, set
`VENUE_READER_DOC_PLUGIN`, `VENUE_READER_DOC_SERVER`, `VENUE_READER_DOC_WIKI`
(server wiki) or `VENUE_READER_DOC_PLUGIN_WIKI`. In the maintainer workspace,
the checker uses the feature containing the current directory, then the feature
containing the script if run elsewhere. Missing dependencies come from `repos/`.
An invalid selected checkout raises an error.

The checker validates Markdown links and anchors, wiki navigation, native help
cross-references/tags and Lua example syntax against local files. It does not
need a published plugin wiki. Keep generated `doc/tags` out of Git.

Keep wiki pages at the repository root, with a Home link and an entry in both
Home and `_Sidebar.md`. Do not put Markdown under test directories: GitHub Wiki
can present those files as documentation pages. Generic server settings and
protocol details remain linked to the server wiki.

## In-editor help

Use `:help venue-reader-development` for the offline reference. The
[native help source](https://github.com/sergluka/venue-reader.nvim/blob/master/doc/venue-reader-development.txt) covers the same topic in Vim help format.
