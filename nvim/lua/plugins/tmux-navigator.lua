-- Under tmux, vim-tmux-navigator moves between Neovim windows and tmux panes.
-- Without tmux, WezTerm holds the panes: move between Neovim windows first, and
-- at the edge ask WezTerm to move to the next pane.
local function navigate(wincmd_key, tmux_cmd, wezterm_direction)
  return function()
    if vim.env.TMUX then
      vim.cmd(tmux_cmd)
      return
    end

    local win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. wincmd_key)
    if vim.api.nvim_get_current_win() == win and vim.env.WEZTERM_PANE then
      vim.system({ "wezterm", "cli", "activate-pane-direction", wezterm_direction })
    end
  end
end

return {
  "christoomey/vim-tmux-navigator",
  lazy = false,
  -- The plugin's own Ctrl+hjkl keys would replace the ones below.
  init = function()
    vim.g.tmux_navigator_no_mappings = 1
  end,
  keys = {
    { "<C-h>", navigate("h", "TmuxNavigateLeft", "Left"), desc = "Go to Left Window/Pane" },
    { "<C-j>", navigate("j", "TmuxNavigateDown", "Down"), desc = "Go to Lower Window/Pane" },
    { "<C-k>", navigate("k", "TmuxNavigateUp", "Up"), desc = "Go to Upper Window/Pane" },
    { "<C-l>", navigate("l", "TmuxNavigateRight", "Right"), desc = "Go to Right Window/Pane" },
  },
}
