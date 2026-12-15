-- https://github.com/mg979/vim-visual-multi/wiki/Quick-start
return {
  "mg979/vim-visual-multi",
  branch = "master",
  event = "VeryLazy",
  -- the plugin removes these blink.cmp insert keys and never restores them
  init = function()
    vim.g.VM_maps = {
      ["I Up Arrow"] = "",
      ["I Down Arrow"] = "",
      ["I Return"] = "",
      ["I CtrlB"] = "",
      ["I CtrlF"] = "",
    }
  end,
}
