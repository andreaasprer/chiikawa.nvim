local utils = require("pets.utils")
local M = {}

local timer
local frames = {}

function M.frame_paths(pet, name)
  local dir = vim.api.nvim_get_runtime_file(("media/%s/%s"):format(pet, name), false)[1]
  local paths = dir and vim.fn.glob(dir .. "/*.png", false, true) or {}
  table.sort(paths, function(a, b)
    return tonumber(vim.fn.fnamemodify(a, ":t:r")) < tonumber(vim.fn.fnamemodify(b, ":t:r"))
  end)
  return paths
end

--- Stop the timer.
function M.stop()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

--- Free the loaded frames' image data in the terminal.
function M.unload()
  for _, frame in ipairs(frames) do
    utils.UnloadFrame(frame)
  end
  frames = {}
end

--- Pause the timer, keeping the current frame.
function M.pause()
  if timer then
    timer:stop()
  end
end

--- Resume after pause().
function M.resume()
  if timer then
    timer:again()
  end
end

--- Play a frame folder on `buf`.
--- opts.paths overrides the folder; opts.on_frame(n) runs right before frame n is drawn.
function M.start(buf, opts)
  opts = vim.tbl_extend("force", { pet = "hachiware", name = "idle", fps = 6 }, opts or {})
  M.stop()

  frames = vim.tbl_map(utils.LoadFrame, opts.paths or M.frame_paths(opts.pet, opts.name))
  if #frames == 0 then
    return
  end
  local current = 0

  local this = assert(vim.uv.new_timer())
  timer = this
  this:start(
    0,
    math.floor(1000 / opts.fps),
    vim.schedule_wrap(function()
      -- stale tick queued before stop()
      if timer ~= this then
        return
      end
      if not vim.api.nvim_buf_is_valid(buf) then
        return M.stop()
      end
      local n = current % #frames + 1
      if n == current or not frames[n]:ready() then
        return
      end
      current = n
      if opts.on_frame then
        opts.on_frame(n)
      end
      utils.ShowFrame(buf, frames[current])
    end)
  )
end

return M
