require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map('n', '<leader>fw', require("telescope").extensions.live_grep_args.live_grep_args, { desc = '[S]earch by [G]rep' })
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
