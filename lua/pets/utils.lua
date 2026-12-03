local M = {}

M.W, M.H = 4, 2
local image

function M.ShowPet(buf)
  local source = vim.api.nvim_get_runtime_file("media/hachiware/idle/1.png", false)[1]
  image = Snacks.image.placement.new(buf, source, {
    pos = { 1, 0 },
    width = M.W,
    height = M.H,
  })
end

function M.HidePet()
  if image then
    image:close()
    image = nil
  end
end

return M
