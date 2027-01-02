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
          Size = [[
SELECT count(*) AS rows,
  pg_size_pretty(pg_table_size('"{schema}"."{table}"'::regclass)) AS data,
  pg_size_pretty(pg_indexes_size('"{schema}"."{table}"'::regclass)) AS indexes,
  pg_size_pretty(pg_total_relation_size('"{schema}"."{table}"'::regclass)) AS total,
  pg_relation_size('"{schema}"."{table}"'::regclass) / nullif(count(*), 0) AS bytes_per_row
FROM "{schema}"."{table}"]],
          ["Column order"] = [[
SELECT row_number() OVER (ORDER BY t.typlen < 0, array_position('{d,i,s,c}', t.typalign::text), a.attnum) AS best,
  a.attnum AS now, a.attname AS column, format_type(a.atttypid, a.atttypmod) AS type,
  CASE WHEN t.typlen < 0 THEN 'any' ELSE t.typlen::text END AS bytes
FROM pg_attribute a
JOIN pg_type t ON t.oid = a.atttypid
WHERE a.attrelid = '"{schema}"."{table}"'::regclass AND a.attnum > 0 AND NOT a.attisdropped
ORDER BY best]],
          ["Mock insert"] = [[
\pset format unaligned
\pset tuples_only on
WITH cols AS (
  SELECT a.attnum, quote_ident(a.attname) AS name, a.attname AS raw, t.typname, t.typtype, t.typcategory,
    format_type(a.atttypid, NULL) AS type, fk.parent, fk.parent_col,
    EXISTS (SELECT FROM pg_index i WHERE i.indrelid = a.attrelid AND i.indisunique AND i.indnkeyatts = 1 AND i.indkey[0] = a.attnum) AS is_unique
  FROM pg_attribute a
  JOIN pg_type t ON t.oid = a.atttypid
  LEFT JOIN LATERAL (
    SELECT c.confrelid::regclass AS parent, quote_ident(p.attname) AS parent_col
    FROM pg_constraint c JOIN pg_attribute p ON p.attrelid = c.confrelid AND p.attnum = c.confkey[1]
    WHERE c.contype = 'f' AND c.conrelid = a.attrelid AND c.conkey = ARRAY[a.attnum] LIMIT 1
  ) fk ON true
  WHERE a.attrelid = '"{schema}"."{table}"'::regclass AND a.attnum > 0 AND NOT a.attisdropped
    AND a.attidentity = '' AND NOT a.atthasdef
)
SELECT format(E'INSERT INTO %s (%s)\nSELECT\n  %s\nFROM generate_series(1, 1000) g;',
  '"{schema}"."{table}"'::regclass, string_agg(name, ', ' ORDER BY attnum),
  string_agg(CASE
    WHEN parent IS NOT NULL AND is_unique THEN format('(ARRAY(SELECT %s FROM %s))[g]', parent_col, parent)
    WHEN parent IS NOT NULL THEN format('(ARRAY(SELECT %s FROM %s))[random(1, (SELECT count(*) FROM %2$s)::int)]', parent_col, parent)
    WHEN typtype = 'e' THEN format('(enum_range(NULL::%s))[random(1, cardinality(enum_range(NULL::%1$s)))]', type)
    WHEN typname = 'bool' THEN 'random() < 0.5'
    WHEN typcategory = 'N' AND is_unique THEN 'g'
    WHEN typcategory = 'N' THEN 'random(1, 100)'
    WHEN typcategory = 'S' THEN format('%L || g', raw || '_')
    WHEN typname IN ('timestamptz', 'timestamp', 'date') THEN 'now() - random() * interval ''365 days'''
    WHEN typname = 'uuid' THEN 'uuidv7()'
    WHEN typname = 'jsonb' THEN 'jsonb_build_object(''n'', g)'
    ELSE 'NULL'
  END, E',\n  ' ORDER BY attnum))
FROM cols;]],
        },
      }
    end,
    keys = {
      { "<leader>db", "<cmd>DBUIToggle<cr>", desc = "Toggle DBUI" },
    },
  },
}
