-- Floating window for the pet;
-- Try:  :lua require("pets").show()   /   .hide()
local utils = require("pets.utils")
local animations = require("pets.animations")
local walk = require("pets.walk")
local M = {}

local W, H = utils.W, utils.H
local WALK_FPS = 6
local win, buf
local augroup = vim.api.nvim_create_augroup("pets", { clear = true })

function M.show()
  if win and vim.api.nvim_win_is_valid(win) then
    return
  end

  buf = vim.api.nvim_create_buf(false, true)
  win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    row = vim.o.lines - vim.o.cmdheight - 1 - H, -- last text rows, above the statusline
    col = vim.o.columns - W, -- right edge
    width = W + 1, -- room for the sub-column shift
    height = H,
    style = "minimal",
    border = "none", -- ignore 'winborder'
    focusable = false,
    zindex = 50,
  })
  vim.wo[win].winblend = 100 -- see-through, so only the image shows

  local paths, on_frame = walk.new(win, "hachiware", "walk")
  animations.start(buf, { paths = paths, fps = WALK_FPS, on_frame = on_frame })

  -- don't wake Neovim while the terminal is in the background
  vim.api.nvim_create_autocmd("FocusLost", { group = augroup, callback = animations.pause })
  vim.api.nvim_create_autocmd("FocusGained", { group = augroup, callback = animations.resume })
end

function M.hide()
  vim.api.nvim_clear_autocmds({ group = augroup })
  animations.stop()
  utils.HidePet()
  animations.unload()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  win = nil
end

function M.setup()
  M.show()
end

return M
