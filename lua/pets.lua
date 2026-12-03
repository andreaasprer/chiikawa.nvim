-- Floating window for the pet;
-- Try:  :lua require("pets").show()   /   .hide()
local utils = require("pets.utils")
local animations = require("pets.animations")
local M = {}

local W, H = utils.W, utils.H
local win, buf

function M.show()
  if win and vim.api.nvim_win_is_valid(win) then
    return
  end

  buf = vim.api.nvim_create_buf(false, true)
  win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    row = vim.o.lines - vim.o.cmdheight - 1 - H, -- last text rows, above the statusline
    col = vim.o.columns - W, -- right edge
    width = W,
    height = H,
    style = "minimal",
    border = "none", -- ignore 'winborder'
    focusable = false,
    zindex = 50,
  })
  vim.wo[win].winblend = 100 -- see-through, so only the image shows

  animations.start(buf)
end

function M.hide()
  animations.stop()
  utils.HidePet()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  win = nil
end

function M.setup()
  M.show()
end

return M
