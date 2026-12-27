-- theme-menu in Sway writes the theme name here. Without this file: sonokai.
local theme_file = vim.fn.expand("~/.local/state/theme/name")
local colorschemes = {
  catppuccin = "catppuccin-mocha",
  everforest = "everforest",
  gruvbox = "gruvbox",
  nord = "nord",
  ["rose-pine"] = "rose-pine-main",
  ["tokyo-night"] = "tokyonight-night",
}

local function read_colorscheme()
  local ok, lines = pcall(vim.fn.readfile, theme_file)
  return ok and colorschemes[lines[1]]
end

local function follow_theme_file()
  vim.uv.new_fs_event():start(theme_file, {}, function()
    vim.schedule(function()
      local colorscheme = read_colorscheme()
      if colorscheme and colorscheme ~= vim.g.colors_name then
        vim.cmd.colorscheme(colorscheme)
      end
    end)
  end)
end

return {
  {
    "sainnhe/sonokai",
    lazy = true,
    -- Sonokai reads its g: options when the colorscheme loads, so set them
    -- in init. LazyVim applies the colorscheme itself (opts below).
    init = function()
      vim.g.sonokai_enable_italic = true
    end,
  },
  {
    "sainnhe/everforest",
    lazy = true,
    init = function()
      vim.g.everforest_transparent_background = 1
    end,
  },
  { "catppuccin/nvim", name = "catppuccin", opts = { transparent_background = true } },
  { "folke/tokyonight.nvim", opts = { transparent = true } },
  { "ellisonleao/gruvbox.nvim", lazy = true, opts = { transparent_mode = true } },
  { "gbprod/nord.nvim", lazy = true, opts = { transparent = true } },
  { "rose-pine/neovim", name = "rose-pine", lazy = true, opts = { styles = { transparency = true } } },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        vim.cmd.colorscheme(read_colorscheme() or "sonokai")
        follow_theme_file()
      end,
    },
  },
}
