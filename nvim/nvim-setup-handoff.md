# Neovim setup — Claude Code handoff

## Goal
Minimal, performant neovim config. Portable across machines via git.
Primary language: Zig. Editor used inside Ghostty terminal.

## Decisions made

### Plugin manager
**Lazy.nvim** — already in use. Keep it.
- Commit `lazy-lock.json` to the dotfiles repo
- On a new machine: clone repo, open nvim, run `:Lazy restore` (not `:Lazy sync`)
- This pins exact plugin versions across machines

### No mason
Install language servers manually via brew or system package manager.
Avoids mason's startup cost and extra abstraction layer.

```bash
# Zig language server
brew install zls
# or build from source alongside your Zig version
```

---

## Plugin list (5 total)

| plugin | purpose |
|---|---|
| `ibhagwan/fzf-lua` | files, buffers, LSP refs, symbols, diagnostics |
| `saghen/blink.cmp` | completion menu with fuzzy built-in, Rust core |
| `neovim/nvim-lspconfig` | LSP wiring (ZLS for Zig) |
| `lewis6991/gitsigns.nvim` | git gutter, inline blame, hunk navigation |
| `stevearc/aerial.nvim` | file outline / symbol structure panel |
| `supermaven-inc/supermaven-nvim` | AI ghost text, no Node.js dependency |

No treesitter required to start. Can be added later — aerial uses it when available for better symbol extraction.

---

## fzf-lua keymap plan

fzf-lua replaces multiple separate plugins — it's just a picker.
Wire LSP actions through it so references, definitions, and symbols
all use the same fzf interface as files and buffers.

```lua
local fzf = require("fzf-lua")

-- files / buffers (already in use)
vim.keymap.set("n", "<leader>ff", fzf.files)
vim.keymap.set("n", "<leader>fb", fzf.buffers)

-- git files
vim.keymap.set("n", "<leader>fg", fzf.git_files)

-- LSP — all through fzf picker, not floating list
vim.keymap.set("n", "gr",         fzf.lsp_references)
vim.keymap.set("n", "gd",         fzf.lsp_definitions)
vim.keymap.set("n", "gD",         fzf.lsp_declarations)

-- symbols
vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols)
vim.keymap.set("n", "<leader>fS", fzf.lsp_workspace_symbols)

-- diagnostics list
vim.keymap.set("n", "<leader>fd", fzf.diagnostics_document)
```

---

## LSP config (ZLS for Zig)

```lua
require("lspconfig").zls.setup({
  -- optional: point to binary if not on PATH
  -- cmd = { "/path/to/zls" },
  on_attach = function(client, bufnr)
    -- enable inlay hints (nvim 0.10+)
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end,
})
```

---

## blink.cmp notes

- Fuzzy completion is built-in — no extra source plugins needed
- Covers: LSP completions, buffer words, path completions
- Sources to enable: `lsp`, `buffer`, `path`
- Pairs with supermaven for ghost text (separate layer, not in completion menu)

---

## gitsigns config notes

- Show `+/-/~` signs in the sign column
- Enable inline virtual text blame (toggle with a keymap)
- Hunk navigation: `]h` / `[h`
- Stage hunk: `<leader>hs`, reset hunk: `<leader>hr`

---

## aerial.nvim notes

- Provides always-on file outline (sidebar or float)
- Solves the "mental map of file structure" problem discussed
- Has built-in fzf-lua integration: `aerial.nvim` + fzf-lua = jump to any symbol via fuzzy search
- Lazy load on first open

---

## Quality-of-life settings to include

```lua
-- inlay hints on by default (nvim 0.10+)
vim.lsp.inlay_hint.enable(true)

-- scrollbar context (install satellite.nvim optionally)
-- shows position, git hunks, diagnostics on scrollbar

-- use ripgrep for fzf-lua grep
-- brew install ripgrep
```

---

## Portability setup

```bash
# Structure
~/.config/nvim/
  init.lua
  lua/
    plugins/    -- one file per plugin or grouped
    options.lua
    keymaps.lua
  lazy-lock.json  -- commit this

# New machine bootstrap
git clone <your-dotfiles> ~/.config/nvim
nvim  # Lazy auto-installs on first launch
# then :Lazy restore to pin to locked versions
```

---

## Debugging (decided: terminal lldb)

Not setting up nvim-dap for now. Debugging comes up occasionally.

```bash
zig build
lldb ./zig-out/bin/yourapp

# common commands
b main          # breakpoint at main
b file.zig:42   # breakpoint at line
run             # start
n               # step over
s               # step into
p varname       # print variable
bt              # backtrace
q               # quit
```

If debugging becomes frequent, revisit: `nvim-dap` + `nvim-dap-ui` + `codelldb` adapter.

---

## What to ask Claude Code

> "Using this handoff doc as context, write a complete `init.lua` for neovim with lazy.nvim managing these plugins: fzf-lua, blink.cmp, nvim-lspconfig (ZLS), gitsigns.nvim, aerial.nvim, supermaven-nvim. Use the keymaps and config notes in the doc. Keep it minimal — one file or split into lua/ if cleaner. No mason, no treesitter."
