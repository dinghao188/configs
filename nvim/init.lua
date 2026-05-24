-- ============================================================================
-- 基础选项
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- 行号
vim.opt.number = true
vim.opt.relativenumber = true

-- 缩进
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

-- 搜索
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- 界面
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.splitbelow = true
vim.opt.splitright = true

-- 系统剪贴板
vim.opt.clipboard = "unnamedplus"

-- 回退与持久化
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("data") .. "/undo"

-- 其他
vim.opt.mouse = "a"
vim.opt.updatetime = 50
vim.opt.timeoutlen = 300

-- ============================================================================
-- 快捷键
-- ============================================================================

-- 取消搜索高亮
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- 窗口导航
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "跳转左窗口" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "跳转右窗口" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "跳转下窗口" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "跳转上窗口" })

-- 保持 visual 模式下的缩进
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- 上下移动选中行
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- 行内快速跳转
vim.keymap.set({ "n", "v" }, "H", "^")
vim.keymap.set({ "n", "v" }, "L", "$")

-- 终端 ESC 退出终端模式
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "退出终端模式" })

-- ============================================================================
-- 自动命令
-- ============================================================================
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

local general = augroup("general", { clear = true })

-- 高亮复制区域
autocmd("TextYankPost", {
  group = general,
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- 终端自动进入 insert 模式
autocmd("TermOpen", {
  group = general,
  command = "startinsert",
})

-- 自动创建 undo 目录
autocmd("BufWritePre", {
  group = general,
  callback = function()
    if vim.opt.undofile:get() then
      vim.fn.mkdir(vim.fn.stdpath("data") .. "/undo", "p")
    end
  end,
})

-- ============================================================================
-- lazy.nvim 引导
-- ============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- ==========================================================================
  -- 主题（必须最先加载，跳过等待）
  -- ==========================================================================
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = false,
      })
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- ==========================================================================
  -- 文件图标
  -- ==========================================================================
  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- ==========================================================================
  -- 状态栏
  -- ==========================================================================
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = true
  },

  -- ==========================================================================
  -- 快速注释
  -- ==========================================================================
  {
    "numToStr/Comment.nvim",
    keys = {
      { "gc", mode = { "n", "v" }, desc = "注释/取消注释" },
      { "gb", mode = { "n", "v" }, desc = "块注释/取消注释" },
    },
    lazy = false,
    config = true,
  },

  -- ==========================================================================
  -- 自动配对
  -- ==========================================================================
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = true,
  },

  -- ==========================================================================
  -- 快速跳转
  -- ==========================================================================
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- ==========================================================================
  -- 快捷键提示
  -- ==========================================================================
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      require("which-key").setup({
        preset = "modern",
      })
      require("which-key").add({
        { "<leader>f", group = "查找" },
        { "<leader>w", proxy = "<c-w>", group = "窗口" },
      })
    end,
  },

  -- ==========================================================================
  -- TODO 注释高亮
  -- ==========================================================================
  {
    "folke/todo-comments.nvim",
    event = "BufRead",
    config = true,
  },

  -- ==========================================================================
  -- fzf 模糊查找
  -- ==========================================================================
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "查找文件" },
      { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "实时 grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "查找 buffer" },
      { "<leader>fh", "<cmd>FzfLua help_tags<CR>", desc = "帮助标签" },
      { "<leader>fr", "<cmd>FzfLua oldfiles<CR>", desc = "最近文件" },
      { "<leader>fc", "<cmd>FzfLua grep_cword<CR>", desc = "搜索光标词" },
    },
    config = function()
      require("fzf-lua").setup({
        defaults = { file_icons = true, git_icons = true },
        winopts = { preview = { default = "bat" } },
      })
    end,
  },
})
