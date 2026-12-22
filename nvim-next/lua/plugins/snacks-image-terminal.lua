return {
  "folke/snacks.nvim",
  opts = function()
    if not vim.env.TMUX then
      return
    end

    local terminal = require("snacks.image.terminal")
    terminal.transform = function(data)
      return "\027Ptmux;" .. data:gsub("\027", "\027\027") .. "\027\\"
    end
    terminal._detect = function(callback)
      local name = "unknown"
      if vim.fn.has("wsl") == 0 then
        name = vim.trim(vim.fn.system({ "tmux", "display-message", "-p", "#{client_termtype}" }))
      end

      terminal._terminal = { terminal = name, version = "unknown" }
      vim.schedule(function()
        callback(terminal._terminal)
      end)
    end
  end,
}
