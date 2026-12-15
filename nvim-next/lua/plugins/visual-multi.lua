-- https://github.com/mg979/vim-visual-multi/wiki/Quick-start
return {
  "mg979/vim-visual-multi",
  branch = "master",
  event = "VeryLazy",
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
