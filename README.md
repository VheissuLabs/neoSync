# neoSync.nvim

> "I'll push my config changes later..." — You, 6 months ago

Tired of SSHing into a machine only to find your neovim config is from the stone age? Sick of making the perfect keybind tweak and losing it forever because you forgot to commit? Yeah, me too.

**neoSync** automatically keeps your neovim config in sync across machines. No more excuses.

- **On open**: Pulls updates if your branch is behind
- **On close**: Prompts for a commit message and pushes changes

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "krlmrr/neosync.nvim",
  config = function()
    require("neosync").setup()
  end,
}
```

## Configuration

```lua
require("neosync").setup({
  config_path = vim.fn.expand("~/.config/nvim"), -- Path to your neovim config repo
  auto_pull = true,                               -- Pull on VimEnter
  auto_push_prompt = true,                        -- Prompt to push on VimLeave
  default_commit_message = nil,                   -- nil = always prompt, or set a default like "sync"
})
```

## Commands

| Command | Description |
|---------|-------------|
| `:NeoSync` | Pull then push (manual full sync) |
| `:NeoSyncPull` | Pull updates from remote |
| `:NeoSyncPush` | Commit and push changes |

## How it works

1. **VimEnter**: Runs `git fetch`, checks if behind, auto-pulls if needed
2. **VimLeave**: Checks for uncommitted changes, prompts for commit message, pushes
3. Empty commit message skips the push (useful when testing)

## License

MIT
