return {
  {
    "tpope/vim-dadbod",
  },
  {
    "kristijanhusak/vim-dadbod-completion",
    dependencies = { "tpope/vim-dadbod" },
    ft = { "sql", "mysql", "plsql" },
    config = function()
      vim.cmd([[call extend(vim_dadbod_completion#reserved_keywords#get(),
        \ ['RETURNING', 'CONFLICT', 'EXCLUDED', 'CHECK', 'JSONB', 'TIMESTAMPTZ'])]])
    end,
  },
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      "tpope/vim-dadbod",
      "kristijanhusak/vim-dadbod-completion",
    },
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_save_location = vim.fn.expand("~/code/databases/scripts")
      -- https://github.com/kristijanhusak/vim-dadbod-ui#table-helpers
      vim.g.db_ui_table_helpers = {
        postgresql = {
          Columns = "SELECT column_name, data_type, column_default, is_nullable FROM information_schema.columns WHERE table_name = '{table}' AND table_schema = '{schema}' ORDER BY ordinal_position",
        },
      }
    end,
    keys = {
      { "<leader>db", "<cmd>DBUIToggle<cr>", desc = "Toggle DBUI" },
    },
  },
}
