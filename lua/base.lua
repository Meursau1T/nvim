-- node 配置（双端兼容：走 fnm default 别名，切换 node 版本无需改配置）
local platform = require('platform')
vim.env.PATH = platform.node_path_entry .. platform.path_sep .. vim.env.PATH

vim.g.node_host_prog = platform.node_bin

-- neovide配置
if vim.g.neovide then
  -- 双端字体：各平台优先用已装字体，h16 绑在各自主字体上
  if platform.is_windows then
    vim.o.guifont = "FiraCode Nerd Font Mono,CaskaydiaCove Nerd Font Mono:h16"
  else
    vim.o.guifont = "CaskaydiaCove Nerd Font Mono,FiraCode Nerd Font Mono:h16"
  end
  vim.g.neovide_cursor_vfx_mode = "pixiedust"
  -- vim.g.neovide_floating_shadow = false -- 内部面板和StatusLine是否有阴影
  -- 从系统剪切板中粘贴
  vim.cmd([[
    noremap <C-S-v> "+p
  ]])
  -- macos remap control and command
  local map = vim.keymap.set
  local opts = { noremap = true, silent = true }

  map({"n", "i", "v", "x", "t"}, "<D-c>", "<C-c>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-u>", "<C-u>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-d>", "<C-d>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-w>", "<C-w>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-a>", "<C-a>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-e>", "<C-e>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-f>", "<C-f>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-b>", "<C-b>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-n>", "<C-n>", opts)
  map({"n", "i", "v", "x", "t"}, "<D-p>", "<C-p>", opts)
  -- 剪切板
  -- map({"n", "i", "v", "c", "t"}, "<D-v>", paste, { silent = true, desc = "Paste" })
  -- map("v", "<D-c>", '"+y', opts)  -- 额外确保 Cmd+C 复制到系统剪切板
end

-- 常用系统配置
vim.g.mapleader = ','
vim.opt.vb = true -- 禁用响铃
vim.g.backspace = 2
vim.cmd([[
    set number
]])
vim.opt.encoding = 'utf-8'
vim.opt.mouse = 'a' -- 允许终端鼠标滚动与复制
vim.opt.hlsearch = true

-- Language
vim.opt.langmenu = 'en_US'

-- Format settings
vim.cmd([[
    set cindent
    set showmatch
    set wildmenu
    set expandtab
]])
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.wildmode = 'longest:list'


-- Reset keymap
vim.opt.virtualedit = 'onemore'

-- lualine settings
vim.cmd [[
  set noshowmode
]] --不再在最下行显示输入模式，因为有状态栏


-- nohls by enter
vim.cmd[[
    noremap <leader><space> :nohlsearch<CR>
]]

-- gutter transparent
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none"})

vim.cmd[[
    noremap <leader>cc :s#_\(\l\)#\u\1#g<CR>:nohlsearch<CR>
]]
