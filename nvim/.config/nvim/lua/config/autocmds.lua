-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Per-language indentation. One width per filetype drives every indent action:
--   tabstop      width a literal <Tab> character is displayed as
--   shiftwidth   width used by Enter/auto-indent, >>, <<, =
--   softtabstop  -1 = follow shiftwidth, so the <Tab>/<BS> keys move by the same amount
-- `tabs = true` keeps real tab characters (gofmt, Makefiles); width is then just display width.
-- Anything not listed falls back to the global defaults in options.lua (2 spaces).
-- A project's .editorconfig still wins, since it is applied after FileType on BufRead.
local indent = {
  python = { width = 4 },
  rust = { width = 4 },
  go = { width = 4, tabs = true },
  cs = { width = 4 },
  razor = { width = 4 },
  c = { width = 2 },
  cpp = { width = 4 },
  cmake = { width = 2 },
  sql = { width = 2 },
  markdown = { width = 2 },
  make = { width = 4, tabs = true },
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_indent", { clear = true }),
  callback = function(ev)
    local ec = vim.b[ev.buf].editorconfig
    if ec and (ec.indent_size or ec.indent_style) then
      return
    end
    local spec = indent[ev.match]
    if not spec then
      return
    end
    local bo = vim.bo[ev.buf]
    bo.expandtab = not spec.tabs
    bo.tabstop = spec.width
    bo.shiftwidth = spec.width
    bo.softtabstop = -1
  end,
})
