local M = {}

M.config = {
  config_path = vim.fn.expand("~/.config/nvim"),
  auto_pull = true,
  auto_push_prompt = true,
  default_commit_message = nil, -- nil = always prompt, string = use as default
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- Pull updates on startup
  if M.config.auto_pull then
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        vim.defer_fn(function()
          M.pull()
        end, 500)
      end,
    })
  end

  -- Push changes on exit
  if M.config.auto_push_prompt then
    vim.api.nvim_create_autocmd("VimLeave", {
      callback = function()
        M.push()
      end,
    })
  end

  -- Manual sync command
  vim.api.nvim_create_user_command("NeoSync", function()
    M.sync()
  end, { desc = "Sync dotfiles (pull then push)" })

  vim.api.nvim_create_user_command("NeoSyncPull", function()
    M.pull(true)
  end, { desc = "Pull dotfiles updates" })

  vim.api.nvim_create_user_command("NeoSyncPush", function()
    M.push(true)
  end, { desc = "Push dotfiles changes" })
end

function M.pull(notify_no_changes)
  local path = M.config.config_path
  vim.fn.jobstart("git -C " .. path .. " fetch", {
    on_exit = function()
      local status = vim.fn.systemlist("git -C " .. path .. " status -uno")
      local behind = false
      for _, line in ipairs(status) do
        if line:match("Your branch is behind") then
          behind = true
          break
        end
      end

      if behind then
        vim.fn.jobstart("git -C " .. path .. " pull", {
          on_exit = function(_, code)
            if code == 0 then
              vim.notify("neoSync: Dotfiles updated!", vim.log.levels.INFO)
            else
              vim.notify("neoSync: Pull failed", vim.log.levels.ERROR)
            end
          end,
        })
      elseif notify_no_changes then
        vim.notify("neoSync: Already up to date", vim.log.levels.INFO)
      end
    end,
  })
end

function M.push(force_prompt)
  local path = M.config.config_path
  local changes = vim.fn.system("git -C " .. path .. " status --porcelain")

  if changes == "" then
    if force_prompt then
      vim.notify("neoSync: No changes to push", vim.log.levels.INFO)
    end
    return
  end

  local msg
  if M.config.default_commit_message and not force_prompt then
    msg = M.config.default_commit_message
  else
    msg = vim.fn.input("Commit message (empty to skip): ")
  end

  if msg ~= "" then
    vim.fn.system("git -C " .. path .. " add -A")
    vim.fn.system("git -C " .. path .. " commit -m " .. vim.fn.shellescape(msg))
    local result = vim.fn.system("git -C " .. path .. " push")
    if vim.v.shell_error == 0 then
      vim.notify("neoSync: Pushed!", vim.log.levels.INFO)
    else
      vim.notify("neoSync: Push failed", vim.log.levels.ERROR)
    end
  end
end

function M.sync()
  M.pull(true)
  vim.defer_fn(function()
    M.push(true)
  end, 1000)
end

return M
