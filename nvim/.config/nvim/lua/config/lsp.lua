-- LSP server configs
vim.lsp.config('gopls', {
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
      gofumpt = true,
      hints = {
        parameterNames = true,
      },
    },
  },
})

vim.lsp.enable('gopls')

vim.lsp.config('zls', {})
vim.lsp.enable('zls')

vim.lsp.config('ts_ls', {})
vim.lsp.enable('ts_ls')

vim.lsp.config('marksman', {})
vim.lsp.enable('marksman')

vim.lsp.config('clangd', {})
vim.lsp.enable('clangd')

-- Diagnostics: built-in [d / ]d jump and open the float; <C-w>d shows it on demand
vim.diagnostic.config({
  float = { border = "rounded" },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_folat({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

-- LSP keymaps (set when an LSP attaches to a buffer)
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local opts = { buffer = args.buf }
    local fzf = require("fzf-lua")
    vim.keymap.set('n', 'gd', fzf.lsp_definitions, opts)
    vim.keymap.set('n', 'gr', fzf.lsp_references, opts)
    vim.keymap.set('n', 'gD', fzf.lsp_declarations, opts)
    vim.keymap.set('n', 'gi', fzf.lsp_implementations, opts)
    vim.keymap.set('n', '<leader>ss', function()
      fzf.lsp_document_symbols({
        symbol_filter = { "Function", "Method", "Struct", "Enum", "Interface", "Constant" },
      })
    end, opts)
    vim.keymap.set('n', '<leader>sS', fzf.lsp_live_workspace_symbols, opts)
    vim.keymap.set('n', '<leader>sd', fzf.diagnostics_document, opts)
    vim.keymap.set('n', '<leader>sD', function()
      fzf.diagnostics_workspace({ severity_only = vim.diagnostic.severity.ERROR })
    end, opts)
    vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({ border = "rounded" }) end, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>lf', function() vim.lsp.buf.format({ async = true }) end, opts)
    vim.keymap.set('n', '<leader>lo', function()
      vim.lsp.buf.code_action({
        context = { only = { 'source.organizeImports' }, diagnostics = {} },
        apply = true,
      })
    end, opts)
    vim.keymap.set('n', '<leader>lh', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end, opts)
    vim.keymap.set('n', '<leader>ls', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('i', '<C-s>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<leader>ld', vim.diagnostic.open_float, opts)

    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'clangd' then
      vim.keymap.set('n', '<leader>lc', '<cmd>LspClangdSwitchSourceHeader<cr>', opts)
    end
  end,
})
