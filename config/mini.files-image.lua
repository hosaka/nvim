-- Image previews in mini.files (experimental).
-- The image is drawn over the preview window with `vim.ui.img` (kitty graphics protocol). Only PNG
-- is supported there, other formats are converted with ImageMagick (`magick`) when it's installed.

local H = {
  extensions = { "avif", "bmp", "gif", "heic", "ico", "jpeg", "jpg", "png", "tif", "tiff", "webp" },
  -- approximate cell height / width, used to fit images into the preview window
  cell_ratio = 2,
  -- approximate cell width in pixels, used to avoid enlarging small images
  cell_width = 10,
  -- larger images are scaled down before sending them to the terminal
  max_pixels = 1000,
  has_magick = vim.fn.executable("magick") == 1,
  ns = vim.api.nvim_create_namespace("mini_files_image"),
  supported = nil, -- terminal support, checked when the explorer opens for the first time
  cache = {}, -- path -> { mtime, data?, width?, height? }, without data if not a readable image
  cache_size = 0,
  loading = {}, -- paths being converted
  shown = nil, -- { id, path, buf, opts }
  pending = false,
}

-- returns pixel size of PNG data
---@param data string
---@return integer?, integer?
function H.png_size(data)
  if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then
    return nil
  end
  local u32 = function(i)
    local a, b, c, d = data:byte(i, i + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
  end
  return u32(17), u32(21)
end

-- returns the cached image for path, starts loading it if missing or changed
---@param path string
function H.get_image(path)
  local stat = vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" then
    return nil
  end
  local mtime = stat.mtime.sec .. "." .. stat.mtime.nsec
  local cached = H.cache[path]
  if cached and cached.mtime == mtime then
    return cached
  end
  if H.loading[path] then
    return nil
  end
  H.loading[path] = true

  local done = function(data)
    H.loading[path] = nil
    local width, height = H.png_size(data or "")
    if H.cache_size >= 50 then
      H.cache, H.cache_size = {}, 0
    end
    H.cache[path] = { mtime = mtime, data = width and data, width = width, height = height }
    H.cache_size = H.cache_size + 1
    H.schedule_update()
  end

  if not H.has_magick then
    return done(path:lower():match("%.png$") and vim.fn.readblob(path) or nil)
  end
  -- first frame only, rotated as the camera intended, scaled down if larger than max_pixels
  local size = string.format("%dx%d>", H.max_pixels, H.max_pixels)
  local cmd = { "magick", path .. "[0]", "-auto-orient", "-resize", size, "png:-" }
  vim.system(cmd, { timeout = 5000 }, function(result)
    vim.schedule(function()
      done(result.code == 0 and result.stdout or nil)
    end)
  end)
end

-- returns the preview window and path when it shows a supported image
---@return integer?, string?
function H.get_preview()
  local state = H.supported and MiniFiles.get_explorer_state()
  for _, win in ipairs(state and state.windows or {}) do
    local ext = win.path:match("%.([^./]+)$")
    if ext and vim.list_contains(H.extensions, ext:lower()) then
      return win.win_id, win.path
    end
  end
end

-- same as mini.files, without tabline, statusline and borders
function H.max_height()
  local has_tabline = vim.o.showtabline == 2 or (vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1)
  return vim.o.lines - vim.o.cmdheight - (has_tabline and 1 or 0) - (vim.o.laststatus > 0 and 1 or 0) - 2
end

-- returns the image size in cells that fits the preview window, and whether width is the limit
---@return integer, integer, boolean
function H.fit(image, win)
  local max_cols, max_rows = vim.api.nvim_win_get_width(win), H.max_height()
  local cols = math.min(max_cols, math.ceil(image.width / H.cell_width))
  local rows = math.ceil(cols * image.height / image.width / H.cell_ratio)
  if rows <= max_rows then
    return math.max(cols, 1), math.max(rows, 1), true
  end
  cols = math.floor(max_rows * H.cell_ratio * image.width / image.height)
  return math.max(cols, 1), max_rows, false
end

function H.clear()
  if H.shown then
    vim.ui.img.del(H.shown.id)
    if vim.api.nvim_buf_is_valid(H.shown.buf) then
      vim.api.nvim_buf_clear_namespace(H.shown.buf, H.ns, 0, -1)
    end
    H.shown = nil
  end
end

function H.update()
  H.pending = false
  local win, path = H.get_preview()
  local image = path and vim.bo.filetype == "minifiles" and H.get_image(path)
  if not (win and image and image.data) then
    return H.clear()
  end

  local cols, rows, width_limited = H.fit(image, win)
  vim.api.nvim_win_resize(win, -1, rows)
  local pos = vim.fn.win_screenpos(win)
  local border = vim.api.nvim_win_get_config(win).border
  local offset = (border == nil or border == "none") and 0 or 1
  -- give only the limiting side, the terminal keeps the aspect ratio
  local opts = { row = pos[1] + offset, col = pos[2] + offset }
  opts[width_limited and "width" or "height"] = width_limited and cols or rows

  local buf = vim.api.nvim_win_get_buf(win)
  if H.shown and H.shown.path == path and H.shown.buf == buf and vim.deep_equal(H.shown.opts, opts) then
    return
  end
  H.clear()
  -- hide the "-Non-text-file-" line under the image
  local blank = string.rep(" ", vim.api.nvim_win_get_width(win))
  vim.api.nvim_buf_set_extmark(buf, H.ns, 0, 0, { virt_text = { { blank } }, virt_text_pos = "overlay" })
  H.shown = { id = vim.ui.img.set(image.data, opts), path = path, buf = buf, opts = opts }
end

-- mini.files updates windows very often, update once they settle
function H.schedule_update()
  if not H.pending then
    H.pending = true
    vim.schedule(H.update)
  end
end

local group = Hosaka.augroup("mini_files_image")

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "MiniFilesExplorerOpen",
  callback = function()
    if H.supported == nil then
      -- note: private function, this is what `:checkhealth vim.health` uses
      local ok, supported = pcall(vim.ui.img._supported, { timeout = 500 })
      H.supported = ok and supported == true
    end
    H.schedule_update()
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "MiniFilesWindowUpdate",
  callback = function(args)
    -- mini.files sets the preview height to its line count (1 for images), keep the image height
    local win, path = H.get_preview()
    local image = win == args.data.win_id and H.cache[path]
    if image and image.data then
      local _, rows = H.fit(image, win)
      vim.api.nvim_win_resize(win, -1, rows)
    end
    H.schedule_update()
  end,
})

vim.api.nvim_create_autocmd("User", { group = group, pattern = "MiniFilesExplorerClose", callback = H.clear })
-- e.g. hides the image under mini.files help window, shows it again after
vim.api.nvim_create_autocmd({ "WinEnter", "VimResized" }, { group = group, callback = H.schedule_update })
