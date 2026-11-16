return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup()
    end,
  },
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require('lualine').setup({
        sections = {
          lualine_c = {
            { 'filename', path = 1 },
          },
        },
      })
    end,
  },
  { 'neovim/nvim-lspconfig' },
  {
    'nvim-treesitter/nvim-treesitter',
    -- main targets Neovim 0.12; the tagged releases are the frozen master API.
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install({
        'go', 'lua', 'json', 'yaml', 'toml', 'bash',
        'markdown', 'markdown_inline', 'javascript', 'typescript', 'tsx',
      })
      vim.api.nvim_create_autocmd('FileType', {
        pattern = {
          'go', 'lua', 'json', 'yaml', 'toml', 'sh', 'bash', 'markdown',
          'javascript', 'typescript', 'typescriptreact',
        },
        -- pcall: no error if a parser is still installing or missing
        callback = function() pcall(vim.treesitter.start) end,
      })
    end,
  },
  {
    "saghen/blink.cmp",
    version = "*",
    opts = {
      keymap = {
        preset = "none",
        ["<C-Space>"] = { "show", "fallback" },
        ["<C-k>"] = { "show_documentation", "hide_documentation" },
        ["<C-e>"] = { "hide" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
      },
      completion = {
        trigger = {
          show_on_keyword = false,
          show_on_trigger_character = false,
        },
        documentation = {
          auto_show = false,
          window = { border = "rounded" },
        },
      },
      sources = {
        default = { "lsp", "buffer", "path" },
      },
    },
  },
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("config.fzf")
    end,
  },
}
