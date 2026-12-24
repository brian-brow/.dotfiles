-- Swap LazyVim's defaults: <leader>e opens at cwd, <leader>E at the project root.
return {
  "nvim-neo-tree/neo-tree.nvim",
  keys = {
    { "<leader>e", "<leader>fE", desc = "Explorer NeoTree (cwd)", remap = true },
    { "<leader>E", "<leader>fe", desc = "Explorer NeoTree (Root Dir)", remap = true },
    -- netrw-style: replace the current window with the file tree, cursor on the current file.
    { "<leader>pv", "<cmd>Neotree filesystem reveal current<cr>", desc = "File tree (this window)" },
    -- Split vertically, then pick the second file from the tree in the new right-hand window.
    { "<leader>px", "<cmd>vsplit | Neotree filesystem reveal current<cr>", desc = "Vertical split + file tree" },
  },
}
