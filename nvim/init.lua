-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
if vim.g.vscode then
  -- Bind 'gr' to trigger VS Code's global reference search across files
  vim.keymap.set("n", "gr", function()
    require("vscode").action("references-view.findReferences")
  end, { desc = "Find all references globally" })
end

vim.api.nvim_create_user_command("Proj", function(opts)
  -- Search zoxide for the project directory
  local result = vim.fn.systemlist(vim.list_extend({ "zoxide", "query" }, opts.fargs))

  if vim.v.shell_error ~= 0 or not result[1] or vim.fn.isdirectory(result[1]) ~= 1 then
    vim.notify("Project not found", vim.log.levels.ERROR)
    return
  end

  -- Open project in a new VS Code window
  local job = vim.fn.jobstart({
    "code",
    "--new-window",
    result[1],
  }, { detach = true })

  if job <= 0 then
    vim.notify("Failed to open VS Code", vim.log.levels.ERROR)
  end
end, { nargs = "+" })

-- Enable lowercase :proj
vim.cmd([[
  cnoreabbrev <expr> proj
    \ (getcmdtype() == ':' && getcmdline() ==# 'proj')
    \ ? 'Proj' : 'proj'
]])

vim.opt.number = true
vim.opt.relativenumber = false
