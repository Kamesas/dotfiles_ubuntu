local eslint_files = {
  "eslint.config.js",
  "eslint.config.mjs",
  "eslint.config.cjs",
  ".eslintrc.js",
  ".eslintrc.cjs",
  ".eslintrc.yaml",
  ".eslintrc.yml",
  ".eslintrc.json",
  ".eslintrc",
}

-- After a WSL restart, eslint_d hangs on the dead port saved in this file.
local function remove_stale_eslint_d_file(root)
  local path = root .. "/node_modules/eslint/.eslint_d"
  local file = io.open(path)
  if not file then
    return
  end
  local pid = tonumber(vim.split(file:read("*l") or "", " ")[3])
  file:close()
  if pid and not vim.uv.kill(pid, 0) then
    os.remove(path)
  end
end

-- https://github.com/mantoni/eslint_d.js#environment-variables
-- Start eslint_d when a JS/TS file opens. Its first lint takes ~7 s, and conform waits only 3 s.
vim.env.ESLINT_D_PPID = tostring(vim.fn.getpid())
local warmed_eslint_roots = {}
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  callback = function(args)
    local root = vim.fs.root(args.buf, eslint_files)
    if root and not warmed_eslint_roots[root] then
      warmed_eslint_roots[root] = true
      remove_stale_eslint_d_file(root)
      pcall(vim.system, { "eslint_d", vim.api.nvim_buf_get_name(args.buf) }, { cwd = root })
    end
  end,
})

return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    local prettier_files = {
      ".prettierrc",
      ".prettierrc.js",
      ".prettierrc.mjs",
      ".prettierrc.cjs",
      ".prettierrc.json",
      ".prettierrc.yaml",
      ".prettierrc.yml",
      "prettier.config.js",
      "prettier.config.mjs",
      "prettier.config.cjs",
    }

    local function js_formatters(bufnr)
      local has_prettier = vim.fs.root(bufnr, prettier_files)
      local has_eslint = vim.fs.root(bufnr, eslint_files)
      local formatters = {}
      if has_eslint then
        remove_stale_eslint_d_file(has_eslint)
        table.insert(formatters, "eslint_d")
      end
      if has_prettier or not has_eslint then
        table.insert(formatters, "prettierd")
      end
      return formatters
    end

    opts.formatters_by_ft = vim.tbl_deep_extend("force", opts.formatters_by_ft or {}, {
      typescript = js_formatters,
      typescriptreact = js_formatters,
      javascript = js_formatters,
      javascriptreact = js_formatters,
      css = { "prettierd" },
      scss = { "prettierd" },
      less = { "prettierd" },
      markdown = { "prettier" },
    })
    opts.formatters = opts.formatters or {}
    opts.formatters.prettier = {
      prepend_args = { "--prose-wrap", "preserve", "--ignore-path", "/dev/null" },
    }
    opts.default_format_opts.lsp_format = "never"
  end,
}
