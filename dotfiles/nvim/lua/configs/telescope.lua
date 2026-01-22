local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local function open_multi_or_default(prompt_bufnr)
  local picker = action_state.get_current_picker(prompt_bufnr)
  local multi = picker:get_multi_selection()

  if #multi > 0 then
    actions.close(prompt_bufnr)
    for _, entry in ipairs(multi) do
      local path = entry.path or entry.filename or entry.value
      if path then
        vim.cmd("edit " .. vim.fn.fnameescape(path))
      end
    end
  else
    actions.select_default(prompt_bufnr)
  end
end

return {
  defaults = {
    mappings = {
      i = {
        ["<Tab>"] = function(prompt_bufnr)
          actions.toggle_selection(prompt_bufnr)
          actions.move_selection_next(prompt_bufnr)
        end,
        ["<S-Tab>"] = function(prompt_bufnr)
          actions.toggle_selection(prompt_bufnr)
          actions.move_selection_previous(prompt_bufnr)
        end,
        ["<CR>"] = open_multi_or_default,
      },

      n = {
        ["<Tab>"] = function(prompt_bufnr)
          actions.toggle_selection(prompt_bufnr)
          actions.move_selection_next(prompt_bufnr)
        end,
        ["<S-Tab>"] = function(prompt_bufnr)
          actions.toggle_selection(prompt_bufnr)
          actions.move_selection_previous(prompt_bufnr)
        end,
        ["<CR>"] = open_multi_or_default,
      },
    },
  },
}

