require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set
local telescope_utils = require("utils.telescope")

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("n", "<leader>ff", telescope_utils.find_files, { desc = "Find files" })
map("n", "<leader>fw", telescope_utils.live_grep, { desc = "Search by grep" })
map("n", "<leader>fl", telescope_utils.live_grep_literal, { desc = "Search literal text" })
map("n", "<leader>fh", telescope_utils.toggle_hidden, { desc = "Toggle hidden search" })
map("n", "<leader>H", function()
  local api = require "nvim-tree.api"
  api.tree.toggle_hidden_filter()
  api.tree.toggle_gitignore_filter()
  vim.g.nvimtree_show_hidden = not vim.g.nvimtree_show_hidden
  vim.notify("Tree hidden files: " .. (vim.g.nvimtree_show_hidden and "ON" or "OFF"))
end, { desc = "Toggle hidden files in tree" })
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
