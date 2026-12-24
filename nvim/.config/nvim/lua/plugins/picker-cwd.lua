-- Make the everyday search keys use cwd; the uppercase variants search the project root.
local function pick(name, opts)
  return function()
    LazyVim.pick(name, opts)()
  end
end

return {
  "folke/snacks.nvim",
  keys = {
    { "<leader><space>", pick("files", { root = false }), desc = "Find Files (cwd)" },
    { "<leader>/", pick("grep", { root = false }), desc = "Grep (cwd)" },
    { "<leader>ff", pick("files", { root = false }), desc = "Find Files (cwd)" },
    { "<leader>fF", pick("files"), desc = "Find Files (Root Dir)" },
    { "<leader>sg", pick("live_grep", { root = false }), desc = "Grep (cwd)" },
    { "<leader>sG", pick("live_grep"), desc = "Grep (Root Dir)" },
    { "<leader>sw", pick("grep_word", { root = false }), desc = "Visual selection or word (cwd)", mode = { "n", "x" } },
    { "<leader>sW", pick("grep_word"), desc = "Visual selection or word (Root Dir)", mode = { "n", "x" } },
  },
}
