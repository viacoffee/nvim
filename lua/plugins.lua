return {
  -- Colourscheme (onedark's highlight groups, repainted with OKLCH palette)
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("onedark").setup {
        style = "darker",
        colors = {
          black = "#12151a",
          bg0 = "#1e2026",
          bg1 = "#24282e",
          bg2 = "#2c3039",
          bg3 = "#353943",
          bg_d = "#181b20",
          bg_blue = "#67b4db",
          bg_yellow = "#d8bd6d",
          fg = "#bdc3cf",
          purple = "#b98ed9",
          green = "#88c27b",
          orange = "#e9a066",
          blue = "#67b4db",
          yellow = "#d8bd6d",
          cyan = "#6dc9bd",
          red = "#eb7d86",
          grey = "#7e8594",
          light_grey = "#989fad",
          dark_cyan = "#53a49a",
          dark_red = "#bf6069",
          dark_yellow = "#b29b55",
          dark_purple = "#9570b0",
          diff_add = "#202b1e",
          diff_delete = "#372022",
          diff_change = "#182a34",
          diff_text = "#194154",
        },
      }
      require("onedark").load()
    end,
  },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    -- master (not the 0.1.x release) supports nvim-treesitter's main branch
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    opts = {
      defaults = {
        prompt_prefix = "   ",
        selection_caret = "  ",
        entry_prefix = "  ",
        sorting_strategy = "ascending",
        file_ignore_patterns = { "%.git/" },
        layout_config = {
          preview_width = 0.55,
          width = 0.87,
          height = 0.50,
        },
      },
    },
  },

  -- Pin a few files, jump between them
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
    keys = {
      { "<leader>a", function() require("harpoon"):list():add() end, desc = "Harpoon add" },
      { "<leader>h", function() local h = require "harpoon" h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon menu" },
      { "<leader>1", function() require("harpoon"):list():select(1) end, desc = "Harpoon 1" },
      { "<leader>2", function() require("harpoon"):list():select(2) end, desc = "Harpoon 2" },
      { "<leader>3", function() require("harpoon"):list():select(3) end, desc = "Harpoon 3" },
    },
  },

  -- LSP: mason installs the server binaries, mason-lspconfig auto-installs
  -- the list below and enables each one. Keymaps/on-attach live in lua/lsp.lua.
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "jedi_language_server", "rubocop", "bashls", "rust_analyzer",
        "gopls", "templ", "sqlls",
        "lua_ls", "cssls", "html", "jsonls",
      },
    },
  },

  -- Completion: blink.cmp (Rust fuzzy matcher, prebuilt binary via version pin).
  -- Sources mirror nvim-cmp's lsp/path/buffer; nothing is preselected.
  {
    "saghen/blink.cmp",
    version = "1.*",
    lazy = false, -- must load before LSP clients attach so capabilities are advertised
    config = function(_, opts)
      require("blink.cmp").setup(opts)
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
    end,
    opts = {
      keymap = {
        preset = "none",
        ["<C-Space>"] = { "show", "hide" },
        ["<C-e>"] = { "hide", "fallback" },
        ["<CR>"] = { "accept", "fallback" }, -- only accepts a manually selected item
        ["<Tab>"] = { "select_next", "fallback" },
        ["<S-Tab>"] = { "select_prev", "fallback" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-u>"] = { "scroll_documentation_up", "fallback" },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = false } },
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
        ghost_text = { enabled = false },
      },
      sources = {
        default = { "lsp", "path", "buffer" },
        providers = { buffer = { min_keyword_length = 3 } },
      },
      signature = { enabled = false },
      fuzzy = { implementation = "prefer_rust" },
    },
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      vim.filetype.add { extension = { goose = "goose" } }
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("GooseParser", { clear = true }),
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").goose = {
            install_info = {
              url = "https://github.com/aardappel/goose",
              revision = "d92c4315eb6be2ba12fc8052ed5a44cc0cf27826",
              location = "tree-sitter",
              generate = true,
              generate_from_json = false,
              queries = "tree-sitter/queries",
            },
          }
        end,
      })
      require("nvim-treesitter").install {
        "lua", "python", "ruby", "rust", "go", "goose", "templ", "bash", "css", "html", "json", "markdown", "sql", "vim", "vimdoc",
      }
      -- start highlighting when a parser is available for the buffer
      vim.api.nvim_create_autocmd("FileType", {
        callback = function() pcall(vim.treesitter.start) end,
      })
    end,
  },

  -- Formatting
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        css = { "prettier" },
        html = { "prettier" },
        ruby = { "rubyfmt" },
      },
    },
  },
}
