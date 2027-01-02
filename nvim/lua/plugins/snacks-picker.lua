local exclude = {
  "node_modules",
  "dist",
  "build",
  ".next",
  ".expo",
  "android",
  "ios",
  "target",
  ".gradle",
  ".godot",
  "storybook-static",
  "*.tsbuildinfo",
}

return {
  { "nvim-telescope/telescope.nvim", enabled = false },
  {
    "folke/snacks.nvim",
    init = function()
      -- Inside tmux, snacks.image cannot see the outer terminal. WezTerm sets
      -- $WEZTERM_PANE, which tmux keeps, so use it to turn on WezTerm support.
      if vim.env.WEZTERM_PANE and not vim.env.SNACKS_WEZTERM then
        vim.env.SNACKS_WEZTERM = "1"
      end
    end,
    keys = {
      {
        "<leader>fr",
        function()
          Snacks.picker.recent({ filter = { cwd = true } })
        end,
        desc = "Recent (cwd)",
      },
      { "<leader>fR", LazyVim.pick("oldfiles"), desc = "Recent (all)" },
    },
    opts = {
      -- Inside tmux this needs `allow-passthrough on` (tmux.conf).
      image = {
        enabled = true,
        -- No preview window when the cursor is on an image path, like <Image src="..."> in tsx
        doc = { float = false },
      },
      picker = {
        win = {
          input = { keys = { ["<a-Tab>"] = { "cycle_win", mode = { "i", "n" } } } },
          list = { keys = { ["<a-Tab>"] = "cycle_win" } },
          preview = { keys = { ["<a-Tab>"] = "cycle_win" } },
        },
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            exclude = exclude,
            auto_close = true,
            layout = { preset = "default", preview = true },
          },
          grep = { hidden = true, ignored = true, exclude = exclude },
          files = {
            exclude = exclude,
            config = function(opts)
              local root = opts.cwd or vim.uv.cwd()
              local notes_dir = vim.fs.joinpath(root, "notes")
              if not opts.dirs and vim.fn.isdirectory(notes_dir) == 1 then
                opts.dirs = { root, notes_dir }
              end
            end,
          },
        },
      },
    },
  },
}
