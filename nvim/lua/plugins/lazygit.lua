-- https://github.com/jesseduffield/lazygit/blob/master/docs/Config.md#configuring-file-editing
local open_file = table.concat({
  'nvim --server "$NVIM" --remote-send "q"',
  'nvim --server "$NVIM" --remote-expr "execute(\'wincmd p\')"',
  'nvim --server "$NVIM" --remote {{filename}}',
}, " && ")

return {
  {
    "folke/snacks.nvim",
    opts = {
      lazygit = {
        config = {
          os = {
            edit = open_file,
            editAtLine = open_file .. ' && nvim --server "$NVIM" --remote-send ":{{line}}<CR>"',
          },
        },
      },
    },
  },
}
