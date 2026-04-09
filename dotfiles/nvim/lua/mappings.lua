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
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
