-- Inlay hints off by default (Hono/Drizzle inferred types are enormous).
-- Toggle per buffer with <leader>uh.
return {
  "neovim/nvim-lspconfig",
  opts = {
    inlay_hints = { enabled = false },
  },
}
