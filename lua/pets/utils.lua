local M = {}

M.W, M.H = 4, 2

local shown
local pending

-- Snacks' debounce timer in p.update is never closed, so every placement
-- (and all it references) stays alive; close it along with the placement.
local function close(p)
  p:close()
  for i = 1, math.huge do
    local name, value = debug.getupvalue(p.update, i)
    if not name then
      break
    elseif name == "timer" then
      if not value:is_closing() then
        value:close()
      end
      break
    end
  end
end

function M.LoadFrame(src)
  return Snacks.image.image.new(src)
end

function M.ShowFrame(buf, frame)
  if pending then
    close(pending)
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
        close(shown)
      end
      shown, pending = p, nil
    end,
  })
  pending = p
end

function M.HidePet()
  if pending then
    close(pending)
  end
  if shown then
    close(shown)
  end
  shown, pending = nil, nil
end

-- Snacks only deletes placements and keeps the image in the terminal for reuse,
-- so free the image data too and let Snacks send it again next time.
function M.UnloadFrame(frame)
  if frame.sent then
    Snacks.image.terminal.request({ a = "d", d = "I", i = frame.id })
    frame.sent = false
  end
end

return M
