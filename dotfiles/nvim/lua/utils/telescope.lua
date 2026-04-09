local M = {}

local hidden_state = vim.g.telescope_include_hidden or false

local function notify_state()
  vim.notify("Telescope hidden search: " .. (hidden_state and "ON" or "OFF"))
end

local function hidden_grep_args()
  if not hidden_state then
    return {}
  end

  return { "--hidden", "--follow", "--glob", "!**/.git/*", "--no-ignore" }
end

function M.toggle_hidden()
  hidden_state = not hidden_state
  vim.g.telescope_include_hidden = hidden_state
  notify_state()
end

function M.find_files()
  require("telescope.builtin").find_files {
    hidden = hidden_state,
    follow = hidden_state,
    no_ignore = hidden_state,
  }
end

function M.live_grep()
  require("telescope").extensions.live_grep_args.live_grep_args {
    additional_args = hidden_grep_args,
  }
end

local function hidden_literal_args()
  local args = hidden_grep_args()
  table.insert(args, "--fixed-strings")
  return args
end

function M.live_grep_literal()
  require("telescope").extensions.live_grep_args.live_grep_args {
    additional_args = hidden_literal_args,
  }
end

return M
