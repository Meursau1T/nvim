-- lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "Shatur/neovim-ayu",
    lazy = false,
    priority = 1000,
  },
  {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({})
    end,
  },
  {
    "cohama/lexima.vim", -- 括号自动补全
    event = "InsertEnter",
  },
  {
    "nvim-treesitter/nvim-treesitter", -- 着色
    event = { "BufReadPost", "BufNewFile" },
    build = ":TSUpdate",
    config = function()
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if not ok then
        return
      end

      configs.setup({
        highlight = {
          enable = true,
          disable = {},
        },
        indent = {
          enable = true,
          disable = {},
        },
        ensure_installed = { "tsx", "typescript", "lua", "json", "css" },
      })
    end,
  },
  {
    "lewis6991/gitsigns.nvim", -- GitBlame和增删标记
    event = { "BufReadPre", "BufNewFile" },
    cond = function()
      return vim.fn.executable("git") == 1
    end,
    config = function()
      require("gitsigns").setup({
        signcolumn = false,
        numhl = true,
        current_line_blame = true,
      })
    end,
  },
  {
    "OXY2DEV/markview.nvim",
    lazy = false,
  },
  {
    "esmuellert/vscode-diff.nvim",
    cmd = { "CodeDiff" },
    dependencies = { "MunifTanjim/nui.nvim" },
  },
  -- {
  --   "williamboman/mason.nvim",
  --   event = { "BufReadPre", "BufNewFile" },
  --   opts = {},
  -- },
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    config = function()
      require("conform").setup({
        format_on_save = {
          timeout_ms = 500,
          lsp_format = "fallback",
        },
        formatters_by_ft = {
          javascript = { "prettier", stop_after_first = true },
          typescript = { "prettier", stop_after_first = true },
          javascriptreact = { "prettier", stop_after_first = true },
          typescriptreact = { "prettier", stop_after_first = true },
        },
      })
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    event = "VimEnter",
    opts = {
      dashboard = { enabled = true },
      bigfile = { enabled = true },
      notifier = { enabled = true },
      quickfile = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      explorer = { enabled = true },
      picker = { enabled = true },
      scroll = { enabled = false },
      image = { enabled = true },
      terminal = { enabled = true },
    },
    keys = {
      { "<leader>gg", function() require("snacks").lazygit() end, desc = "Lazygit" },
      { "<leader>gb", function() require("snacks").git.blame_line() end, desc = "Git Blame Line" },
      { "<leader>gB", function() require("snacks").gitbrowse() end, desc = "Git Browse" },
      { "<leader>gf", function() require("snacks").lazygit.log_file() end, desc = "Lazygit Current File History" },
      { "<leader>fgs", function() require("snacks").picker.git_status() end, desc = "Git status" },
      { "<leader>fb", function() require("snacks").picker.buffers({ current = false }) end, desc = "Buffer list" },
      { "<leader>ff", function() require("snacks").picker.files() end, desc = "File list" },
      { "<leader>fl", function() require("snacks").picker.grep() end, desc = "Grep words" },
      { "<leader>fk", function() require("snacks").picker.grep_word() end, desc = "Grep current word" },
      {
        "<leader>fe",
        function()
          require("snacks").explorer({
            layout = { preset = "default", preview = false, reverse = false },
            auto_close = true,
            win = {
              list = {
                keys = {
                  ["<c-c>"] = "explorer_close",
                },
              },
            },
          })
        end,
        desc = "Explorer",
      },
      { "T", function() require("snacks").terminal.toggle() end, desc = "Toggle terminal" }, -- 原 lspsaga T
      { "]]", function() require("snacks").words.jump(vim.v.count1) end, desc = "Next Reference", mode = { "n", "t" } },
      { "[[", function() require("snacks").words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = { "n", "t" } },
    },
  },
}, { defaults = { lazy = true }, })

-- 原生 LSP 配置（0.11+ 内置 vim.lsp.config/enable，无需 nvim-lspconfig 插件）
-- 诊断显示（virtual_lines 为 0.11+ 增强：当前行内嵌显示完整诊断）
vim.diagnostic.config({
  virtual_text = true,
  virtual_lines = { current_line = true },
  signs = false,
  underline = true,
  update_in_insert = false,
  severity_sort = false,
})

-- TS/JS/Vue：使用本机 npm 全局的 typescript-language-server（tsgo 未安装）
local platform = require('platform')
vim.lsp.config("ts_ls", {
  cmd = { platform.ts_server_cmd, "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
  init_options = {
    plugins = {
      {
        name = "@vue/typescript-plugin",
        location = platform.npm_global_modules,
        languages = { "vue" },
      },
    },
  },
})
vim.lsp.enable({ "ts_ls" })

-- LSP 快捷键（沿用原 lspsaga 按键；K 悬浮文档为 0.11+ 原生默认，无需映射）
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { noremap = true, silent = true, buffer = args.buf }
    vim.keymap.set("n", "<C-k>", vim.diagnostic.open_float, opts) -- 行诊断浮窗
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)       -- 跳转定义
    vim.keymap.set("n", "gr", vim.lsp.buf.rename, opts)           -- 重命名
    vim.keymap.set("n", "go", vim.lsp.buf.document_symbol, opts)  -- 符号大纲

    -- 原生 LSP 补全（替代 nvim-cmp）
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})
vim.opt.completeopt = { "menuone", "noinsert", "popup", "fuzzy" }
