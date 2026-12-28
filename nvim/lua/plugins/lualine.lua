local function plain_theme()
  local theme = vim.deepcopy(require("lualine.utils.loader").load_theme("auto"))
  local line = theme.normal.c
  for _, sections in pairs(theme) do
    if sections.a then
      sections.a = { fg = sections.a.bg, bg = line.bg, gui = "bold" }
    end
    sections.b, sections.c, sections.x, sections.y, sections.z = line, line, line, line, line
  end
  return theme
end

return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options.theme = plain_theme
    opts.options.section_separators = ""
    opts.options.component_separators = "│"

    -- One section on each side, because lualine draws separators only inside a section.
    local sections = opts.sections
    local mode = {
      "mode",
      color = function()
        return "lualine_a" .. require("lualine.highlight").get_mode_suffix()
      end,
    }
    sections.lualine_c = vim.list_extend({ mode, "branch" }, sections.lualine_c)
    sections.lualine_x = vim.list_extend(sections.lualine_x, sections.lualine_y)
    sections.lualine_a, sections.lualine_b, sections.lualine_y, sections.lualine_z = {}, {}, {}, {}

    local function macro_recording()
      local reg = vim.fn.reg_recording()
      if reg == "" then
        return ""
      end
      return "  REC @" .. reg
    end

    table.insert(sections.lualine_x, 1, {
      macro_recording,
      color = { fg = "#ff5555", gui = "bold" },
    })

    vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
      callback = function()
        require("lualine").refresh()
      end,
    })
  end,
}
