-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.relativenumber = false
vim.g.autoformat = false

-- Make the <Tab>/<BS> keys always move by 'shiftwidth', even when a filetype
-- plugin changes shiftwidth without touching softtabstop. Per-language widths
-- live in config/autocmds.lua.
vim.opt.softtabstop = -1
