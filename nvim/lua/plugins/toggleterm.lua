return {
  "akinsho/toggleterm.nvim",
  keys = {
    { "<C-.>", "<cmd>1ToggleTerm direction=float<cr>", desc = "Toggle floating terminal 1", mode = { "n", "t" } },
    { "<C-,>", "<cmd>2ToggleTerm direction=float<cr>", desc = "Toggle floating terminal 2", mode = { "n", "t" } },
  },
  opts = {
    size = function(term)
      if term.direction == "horizontal" then
        return 20
      elseif term.direction == "vertical" then
        return math.floor(vim.o.columns * 0.4)
      end
    end,
    direction = "float",
    float_opts = {
      border = "curved",
      width = function()
        return math.floor(vim.o.columns * 0.9)
      end,
      height = function()
        return math.floor(vim.o.lines * 0.9)
      end,
      winblend = 0,
    },
    on_open = function(term)
      vim.cmd("startinsert!")
      vim.keymap.set("t", "<C-BS>", "<C-w>", { buffer = term.bufnr, desc = "Delete word backward" })
      if vim.env.TMUX then
        vim.keymap.set({ "n", "t" }, "<C-h>", function()
          vim.system({ "tmux", "select-pane", "-L" })
        end, { buffer = term.bufnr, desc = "Go to Left Pane" })
        vim.keymap.set({ "n", "t" }, "<C-l>", function()
          vim.system({ "tmux", "select-pane", "-R" })
        end, { buffer = term.bufnr, desc = "Go to Right Pane" })
      else
        vim.keymap.set("t", "<C-H>", "<C-w>", { buffer = term.bufnr, desc = "Delete word backward" })
      end
      vim.keymap.set("t", "<C-;>", [[<C-\><C-n>]], { buffer = term.bufnr, desc = "Exit terminal mode" })
    end,
    scrollback = 1500,
    env = { TERM = "xterm-256color" },
  },
}
