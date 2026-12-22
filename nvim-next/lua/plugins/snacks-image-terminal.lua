return {
  "folke/snacks.nvim",
  opts = function()
    if not (vim.env.TMUX and vim.env.WEZTERM_PANE) then
      return
    end

    local terminal = require("snacks.image.terminal")
    terminal._terminal = { terminal = "wezterm", version = "unknown" }
    terminal.transform = function(data)
      return "\027Ptmux;" .. data:gsub("\027", "\027\027") .. "\027\\"
    end
  end,
}
