-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Keep the eslint LSP for diagnostics only. Its format-on-save is slow and
-- freezes the cursor. eslint_d runs the fixes instead (see plugins/conform.lua).
vim.g.lazyvim_eslint_auto_format = false

vim.g.trouble_lualine = false

vim.o.relativenumber = false
vim.opt.spelllang = { "en_us" }
vim.o.breakindent = true
vim.o.breakindentopt = "list:-1"

vim.o.langmap = "ЙЦУКЕНГШЩЗФІВАПРОЛДЯЧСМИТЬ;QWERTYUIOPASDFGHJKLZXCVBNM,"
  .. "йцукенгшщзфівапролдячсмить;qwertyuiopasdfghjklzxcvbnm"

-- Write in place. Otherwise the file is gone for a moment on save, and Metro crashes with ENOENT.
vim.o.backupcopy = "yes"

if vim.fn.has("wsl") == 1 then
  local osc52 = require("vim.ui.clipboard.osc52")

  local function copy(register, selection)
    return function(lines, regtype)
      osc52.copy(register)(lines, regtype)
      vim.system(
        { "xclip", "-quiet", "-i", "-selection", selection },
        { stdin = table.concat(lines, "\n"), detach = true }
      )
    end
  end

  vim.g.clipboard = {
    name = "xclip + OSC 52",
    copy = { ["+"] = copy("+", "clipboard"), ["*"] = copy("*", "primary") },
    paste = {
      ["+"] = { "timeout", "1", "xclip", "-o", "-selection", "clipboard" },
      ["*"] = { "timeout", "1", "xclip", "-o", "-selection", "primary" },
    },
  }
end
