-- Neovim config using lazy.nvim with full IDE features

-- Leader key
vim.g.mapleader = " "  -- Space as leader
vim.g.maplocalleader = " "
vim.opt.termguicolors = true

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  -- THEME: Dracula
  {
    "Mofiqul/dracula.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd([[colorscheme dracula]])
    end
  },

  -- LSP
  { "neovim/nvim-lspconfig" },
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup()
    end
  },

  -- Autocompletion
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "L3MON4D3/LuaSnip" },
  { "rafamadriz/friendly-snippets" },
  { "onsails/lspkind-nvim" },

  -- Auto-close brackets + CMP integration
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({})
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
    end
  },

  -- Treesitter (fixed for first-run)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    opts = {
      ensure_installed = {
        "lua", "rust", "go", "python", "c", "cpp", "javascript",
      },
      highlight = { enable = true },
    },
  },

  -- File Explorer (OIL)
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        view_options = { show_hidden = true },
      })
    end
  },

  -- Statusline
  { "nvim-lualine/lualine.nvim" },

  -- Bufferline UI
  { "akinsho/bufferline.nvim" },

  -- Git
  { "lewis6991/gitsigns.nvim" },
  { "tpope/vim-fugitive" },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }
  },

  -- Debugging
  { "mfussenegger/nvim-dap" },

  -- Go support
  {
    "ray-x/go.nvim",
    dependencies = { "ray-x/guihua.lua", "neovim/nvim-lspconfig", "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("go").setup({
        goimport = "gopls",
        fillstruct = "gopls",
        gofmt = "gofmt",
        max_line_len = 120,
        tag_transform = false,
        test_runner = "go test",
        lsp_cfg = true,
        lsp_on_attach = true,
        dap_debug = true,
        luasnip = true,
        disable_defaults = true,
      })
    end,
    ft = { "go", "gomod" },
  },

  -- Python support
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    config = function()
      local path = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      require("dap-python").setup(path)
    end
  },

  -- Null-ls for formatters/linters
  {
    "jose-elias-alvarez/null-ls.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- Python venv selector
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim" },
    opts = {},
    event = "VeryLazy",
  },
})

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Lualine
require("lualine").setup()

-- Bufferline
require("bufferline").setup{}

-- Gitsigns
require("gitsigns").setup()

-- Treesitter is already configured via opts in lazy.nvim

-- CMP Setup
local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup({
  preselect = cmp.PreselectMode.None,
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.select_next_item()
      else fallback()
      end
    end, {'i', 's'}),
    ['<CR>']  = cmp.mapping.confirm({ select = false }),
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
    { name = 'buffer' },
    { name = 'path' },
  }),
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
  formatting = {
    format = require('lspkind').cmp_format({
      mode = 'symbol_text',
      maxwidth = 50,
      ellipsis_char = '...',
    })
  },
  experimental = {
    ghost_text = true,
  },
})

-- Telescope keymaps
local builtin = require('telescope.builtin')

vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = "Find files", noremap = true, silent = true })
vim.keymap.set('n', '<leader>fg', builtin.live_grep,  { desc = "Live grep", noremap = true, silent = true })
vim.keymap.set('n', '<leader>fb', builtin.buffers,    { desc = "Buffers", noremap = true, silent = true })
vim.keymap.set('n', '<leader>fh', builtin.help_tags,  { desc = "Help tags", noremap = true, silent = true })

-- LSP keymaps
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })
vim.keymap.set("n", "gr", vim.lsp.buf.references, { desc = "List references" })
vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Show documentation" })
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })

-- Python virtualenv selector
vim.keymap.set("n", "<leader>vs", ":VenvSelect<CR>", { desc = "Select virtualenv" })

