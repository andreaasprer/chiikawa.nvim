local M = {}

M.W, M.H = 4, 2

local shown
local pending

function M.LoadFrame(src)
  return Snacks.image.image.new(src)
end

function M.ShowFrame(buf, frame)
  if pending then
    pending:close()
  end
  local win = vim.fn.bufwinid(buf)
  local p ---@type snacks.image.Placement
  p = Snacks.image.placement.new(buf, frame.src, {
    pos = { 1, 0 },
    width = win ~= -1 and vim.api.nvim_win_get_width(win) or M.W, -- fill the pet window
    height = M.H,
    -- Snacks moves the real cursor to draw (WezTerm), so save/restore it
    on_update_pre = function()
      Snacks.image.terminal.write("\x1b7")
    end,
    on_update = function()
      Snacks.image.terminal.write("\x1b8")
      if p ~= pending then
        return
      end
      -- close the old frame only once the new one is drawn, or it blinks
      if shown then
        shown:close()
      end
      shown, pending = p, nil
    end,
  })
  pending = p
end

function M.HidePet()
  if pending then
    pending:close()
  end
  if shown then
    shown:close()
  end
  shown, pending = nil, nil
end

return M
