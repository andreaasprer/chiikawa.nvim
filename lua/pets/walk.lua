-- Smooth walking: a window can only move whole columns, so each frame is
-- pre-shifted a few pixels inside a canvas one column wider than the pet,
-- and the window hops a column whenever that shift wraps back to 0.
local utils = require("pets.utils")
local animations = require("pets.animations")
local M = {}

M.PX_PER_FRAME = 4 -- sprite pixels moved per frame; #frames * this must be a multiple of the cell width

local function mtime(path)
  local st = vim.uv.fs_stat(path)
  return st and st.mtime.sec or -1
end

-- Cached copies of `srcs`, frame n shifted right by offset(n) px.
local function shifted(srcs, dir, cell, offset)
  vim.fn.mkdir(dir, "p")
  local paths, jobs = {}, {}
  for n, src in ipairs(srcs) do
    local p = offset(n)
    local dst = ("%s/%d-%d.png"):format(dir, n, p)
    paths[n] = dst
    if mtime(dst) < mtime(src) then
      -- pad p px on the left and the rest of a cell on the right
      jobs[#jobs + 1] = vim.system({
        "magick",
        src,
        "-background",
        "none",
        "-splice",
        p .. "x0",
        "-gravity",
        "east",
        "-splice",
        (cell - p) .. "x0",
        dst,
      })
    end
  end
  for _, job in ipairs(jobs) do
    job:wait()
  end
  return paths
end

--- Frame paths for `pet`/`name` and an on_frame(n) that walks `win` right.
function M.new(win, pet, name)
  local srcs = animations.frame_paths(pet, name)
  if #srcs == 0 then
    return srcs, function() end
  end
  local width = vim.system({ "magick", "identify", "-format", "%w", srcs[1] }):wait().stdout
  local cell = math.floor(tonumber(width) / utils.W)
  local function offset(n)
    return (n * M.PX_PER_FRAME) % cell
  end

  local dir = ("%s/pets/%s/%s"):format(vim.fn.stdpath("cache"), pet, name)
  local paths = shifted(srcs, dir, cell, offset)

  local function on_frame(n)
    if offset(n) >= offset(n - 1) or not vim.api.nvim_win_is_valid(win) then
      return
    end
    local cfg = vim.api.nvim_win_get_config(win)
    local col = cfg.col + 1
    if col > vim.o.columns - cfg.width then
      col = 0
    end
    vim.api.nvim_win_set_config(win, { relative = "editor", row = cfg.row, col = col })
  end

  return paths, on_frame
end

return M
