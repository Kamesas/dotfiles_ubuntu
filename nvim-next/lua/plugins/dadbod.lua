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
          Columns = [[
SELECT c.column_name, c.data_type, c.column_default, c.is_nullable,
  string_agg(pg_get_constraintdef(con.oid), ', ') AS rules
FROM information_schema.columns c
LEFT JOIN pg_constraint con
  ON con.conrelid = '"{schema}"."{table}"'::regclass
  AND con.contype <> 'n'
  AND c.ordinal_position = ANY(con.conkey)
WHERE c.table_name = '{table}' AND c.table_schema = '{schema}'
GROUP BY c.column_name, c.data_type, c.column_default, c.is_nullable, c.ordinal_position
ORDER BY c.ordinal_position]],
        },
      }
    end,
    keys = {
      { "<leader>db", "<cmd>DBUIToggle<cr>", desc = "Toggle DBUI" },
    },
  },
}
