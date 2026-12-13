---Markdown helpers.
local M = {}

---Align the `|` separated table currently selected in visual mode.
function M.format_table()
  local start_line, end_line = vim.fn.line('v'), vim.fn.line('.')
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end

  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  local rows, widths = {}, {}
  for _, line in ipairs(lines) do
    local cells = {}
    for cell in line:gmatch('[^|]+') do
      cell = vim.trim(cell)
      cells[#cells + 1] = cell
    end
    rows[#rows + 1] = cells
    for i, cell in ipairs(cells) do
      widths[i] = math.max(widths[i] or 0, vim.fn.strdisplaywidth(cell))
    end
  end

  local formatted = {}
  for _, cells in ipairs(rows) do
    local out = {}
    for i, cell in ipairs(cells) do
      local width = widths[i] or 1
      if cell:match('^%-+$') then
        out[i] = string.rep('-', width)
      else
        out[i] = cell .. string.rep(' ', width - vim.fn.strdisplaywidth(cell))
      end
    end
    formatted[#formatted + 1] = '| ' .. table.concat(out, ' | ') .. ' |'
  end

  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, formatted)
end

return M
