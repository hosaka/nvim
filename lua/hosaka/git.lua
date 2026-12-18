--- Help with frequently used Git commands, built on mini.git and mini.diff
--- Call `setup()` after `require("mini.git").setup()`.
---@class hosaka.git
local HosakaGit = {}

local H = {}

local MiniDiff = require("mini.diff")
local MiniGit = require("mini.git")

---@class hosaka.git.Config
---@field blame_width? integer
H.default_config = {
  -- highlight groups of the commit hashes, a commit always gets the same one
  hash_groups = {
    "MiniIconsAzure",
    "MiniIconsBlue",
    "MiniIconsCyan",
    "MiniIconsGreen",
    "MiniIconsOrange",
    "MiniIconsPurple",
    "MiniIconsYellow",
  },
  -- the author column is as wide as the longest author, but at most this many cells
  author_width = 20,
  -- width of the blame window, nil fits the hash, author and date
  blame_width = nil,
}

---@type hosaka.git.Config
HosakaGit.config = vim.deepcopy(H.default_config)

--- Where `<CR>` opens a commit
---@class hosaka.git.Target
---@field sha string
---@field path? string the file whose patch to open
---@field line? integer the line of that file to put the cursor on
---@field kind? "+"|"-"|" " added, removed or unchanged line, removed lines count the lines before the commit

--- A changed line in the line history
---@class hosaka.git.Change: hosaka.git.Target
---@field text string

--- A commit in the log
---@class hosaka.git.LogEntry
---@field sha string
---@field author string
---@field time string unix time
---@field summary string
---@field path? string the file in the log of a file or the line history
---@field changes hosaka.git.Change[] the changed lines in the line history

H.ns = vim.api.nvim_create_namespace("hosaka_git")

-- One line per commit: hash, author, date and summary, tab separated so the authors can be aligned
H.log_format = "--pretty=format:%H%x09%an%x09%at%x09%s"

H.change_groups = { ["+"] = "Added", ["-"] = "Removed" }

-- buffer name of a file at a commit, opened with `<CR>` on a diff line
H.file_at_commit = "^minigit://%d+/.*show (%x+~?):(.*)$"

---@param msg string
---@param level? integer
function H.notify(msg, level)
  vim.notify(string.format("(hosaka.git) %s", msg), level)
end

---@param config? hosaka.git.Config
function HosakaGit.setup(config)
  HosakaGit.config = vim.tbl_deep_extend("force", vim.deepcopy(H.default_config), config or {})

  -- `q` closes, `<CR>` shows what's under the cursor
  local group = require("hosaka").augroup("git")
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    pattern = "minigit://*",
    callback = function(event)
      H.map_window(event.buf)
    end,
  })

  -- Maps `q` and `<CR>` in every mini.git window, `q` in Git's editor
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "gitcommit", "gitrebase" },
    callback = function(event)
      vim.keymap.set("n", "q", H.abort_edit, { buf = event.buf, desc = "Abort" })
    end,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniGitCommandSplit",
    callback = function(event)
      H.render_log(event.data)
      H.render_blame(event.data)
    end,
  })
end

--- Toggles the blame of the current buffer in a split on the left
function HosakaGit.blame()
  -- toggle from either window
  local blame_win = vim.w.blame_source and vim.api.nvim_get_current_win() or vim.w.blame_win
  if blame_win and vim.api.nvim_win_is_valid(blame_win) then
    return vim.api.nvim_win_close(blame_win, true)
  end

  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or path == "" then
    return H.notify("Nothing to blame in this buffer", vim.log.levels.WARN)
  end
  -- blame the buffer text, so unsaved edits stay aligned
  vim.cmd({
    cmd = "Git",
    args = { "blame", "--line-porcelain", "--contents", H.escape(H.buffer_contents()), "--", H.escape(path) },
    mods = { split = "aboveleft", vertical = true },
  })
end

--- Shows the commit of the line at the cursor in a popup
function HosakaGit.blame_line()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or path == "" then
    return H.notify("Nothing to blame in this buffer", vim.log.levels.WARN)
  end
  local contents, line, cwd = H.buffer_contents(), vim.fn.line("."), vim.fs.dirname(path)
  local blame = { "git", "-C", cwd, "blame", "--line-porcelain", "-L", line .. "," .. line, "--contents", contents }
  local result = vim.system(vim.list_extend(blame, { "--", path }), { text = true }):wait()
  os.remove(contents)
  if result.code ~= 0 then
    return H.notify(vim.trim(result.stderr), vim.log.levels.WARN)
  end
  local entry = H.parse_blame(result.stdout)[1]
  if entry.sha:match("^0+$") then
    return H.notify("Not committed yet")
  end

  local message = vim
    .system({ "git", "-C", cwd, "show", "--no-patch", "--format=%B", entry.sha }, { text = true })
    :wait()
  local rows = { H.commit_chunks(entry.sha, entry.author, entry["author-time"], H.author_width({ entry })) }
  for _, text in ipairs(vim.split(vim.trim(message.stdout), "\n")) do
    rows[#rows + 1] = { { text } }
  end
  local buf =
    vim.lsp.util.open_floating_preview(vim.tbl_map(H.row_text, rows), "", { focus_id = "hosaka_git_blame_line" })
  H.set_rows(buf, rows)
end

--- The log in the blame style, one line per commit. `<CR>` shows the commit.
---@param path? string only the commits that changed this file (following renames), `<CR>` opens them at the file
function HosakaGit.log(path)
  local args = { "log", H.escape(H.log_format), "--topo-order" }
  if path then
    vim.list_extend(args, { "--name-only", "--follow", "--", H.escape(path) })
  end
  vim.cmd({ cmd = "Git", args = args })
end

--- History of the line at the cursor, or of the selected lines, in the log style: the commits that
--- changed them, each followed by its change. `<CR>` shows the commit at that line.
--- Works with uncommitted edits (the lines are matched to HEAD first) and in files at a commit.
function HosakaGit.line_history()
  local from, to = vim.fn.line("v"), vim.fn.line(".")
  from, to = math.min(from, to), math.max(from, to)
  if vim.fn.mode():find("^[vV\22]") then
    vim.cmd("normal! \27")
  end

  -- a file at a commit, opened with `<CR>` on a diff line
  local commit, path = vim.api.nvim_buf_get_name(0):match(H.file_at_commit)
  local range = commit and { root = H.git_root(vim.fn.getcwd()), commit = commit, path = path, from = from, to = to }
    or H.range_at_head(from, to)
  if range == nil or range.root == nil then
    return
  end
  local line_range = ("-L%d,%d:%s"):format(range.from, range.to, range.path)
  vim.cmd({
    cmd = "Git",
    args = { "-C", H.escape(range.root), "log", H.escape(H.log_format), H.escape(line_range), range.commit },
  })
end

--- Commits the staged changes, with the diff of them below the message.
---@param amend? boolean add them to the last commit instead, keeping its message
function HosakaGit.commit(amend)
  -- `git diff --quiet` exits with 1 when there are differences
  local data = MiniGit.get_buf_data(0)
  local cwd = data and data.root or vim.fn.getcwd()
  if vim.system({ "git", "-C", cwd, "diff", "--cached", "--quiet" }):wait().code == 0 then
    return H.notify("Nothing is staged", vim.log.levels.WARN)
  end
  vim.cmd(amend and "Git commit --amend --no-edit" or "Git commit --verbose")
end

--- Shows the reference text of the current buffer in a split, in diff mode.
function HosakaGit.diff_split()
  local data = MiniDiff.get_buf_data(0)
  if not (data and data.ref_text) then
    return H.notify("No mini.diff reference for this buffer")
  end
  local buf, filetype = vim.api.nvim_get_current_buf(), vim.bo.filetype
  vim.cmd("diffthis | leftabove vnew")
  local ref = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(ref, 0, -1, false, vim.split((data.ref_text:gsub("\n$", "")), "\n"))
  vim.bo.buftype, vim.bo.bufhidden, vim.bo.modifiable, vim.bo.filetype = "nofile", "wipe", false, filetype
  vim.cmd("diffthis")

  -- `[c` and `]c` aren't remapped, so they are the diff jumps instead of mini.bracketed's comments
  local keys = {
    q = {
      function()
        vim.api.nvim_buf_delete(ref, { force = true })
      end,
      "Close diff",
    },
    ["[c"] = { "[c", "Previous change" },
    ["]c"] = { "]c", "Next change" },
  }
  for lhs, key in pairs(keys) do
    for _, b in ipairs({ buf, ref }) do
      vim.keymap.set("n", lhs, key[1], { buf = b, desc = key[2] })
    end
  end
  vim.api.nvim_create_autocmd("BufWipeout", {
    buf = ref,
    once = true,
    callback = function()
      vim.cmd("diffoff!")
      for lhs in pairs(keys) do
        pcall(vim.keymap.del, "n", lhs, { buf = buf })
      end
    end,
  })
end

H.map_window = function(buf)
  if vim.b[buf].hosaka_git_mapped then
    return
  end
  vim.b[buf].hosaka_git_mapped = true
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buf = buf, desc = "Close" })
  vim.keymap.set("n", "<CR>", H.show_at_cursor, { buf = buf, desc = "Show at cursor" })
end

-- In Git editor `:wq` goes ahead and `q` aborts. Closing the editor isn't enough:
-- Git reads what was saved, and `--amend` starts with a message. An empty file aborts.
H.abort_edit = function()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {})
  vim.cmd("silent write | quit")
end

H.show_at_cursor = function()
  if vim.api.nvim_buf_get_name(0):find(H.file_at_commit) then
    return HosakaGit.line_history()
  end
  -- `MiniGit.show_at_cursor()` reads the word under the cursor, so jump to the hash of log lines first
  local line = vim.api.nvim_get_current_line()
  local col = line:match("^[%s*|/\\]*()%x%x%x%x%x%x%x+%f[%s]") or line:match("^commit ()%x+")
  if col then
    vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col - 1 })
  end
  MiniGit.show_at_cursor()
end

-- Shows a commit with the cursor on the target line of its patch, unfolded:
-- opening a commit from a line is to see how that line changed
---@param cwd string
---@param target hosaka.git.Target
H.show_commit = function(cwd, target)
  if target.path then
    vim.api.nvim_create_autocmd("User", {
      pattern = "MiniGitCommandSplit",
      once = true,
      callback = function(event)
        if vim.tbl_contains(event.data.git_command, target.sha) then
          H.reveal(event.data.win_stdout, target)
        end
      end,
    })
  end
  vim.cmd({ cmd = "Git", args = { "-C", H.escape(cwd), "show", "--stat", "--patch", target.sha } })
end

---@param win integer window showing the commit
---@param target hosaka.git.Target
H.reveal = function(win, target)
  local read, file_row, row = H.patch_reader(), nil, nil
  for i, line in ipairs(vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(win), 0, -1, false)) do
    local kind, line_nr = read(line)
    if line:find("^diff ") then
      if file_row then
        break -- the file is done, the line wasn't in it
      end
      file_row = vim.endswith(line, " b/" .. target.path) and i or nil
    elseif file_row and kind and (kind == "-") == (target.kind == "-") and line_nr == target.line then
      row = i
      break
    end
  end
  if file_row then
    vim.api.nvim_win_set_cursor(win, { row or file_row, 0 })
    vim.api.nvim_win_call(win, function()
      vim.cmd(row and "normal! zvzz" or "normal! zvzt")
    end)
  end
end

-- Returns a function to call with each line of a patch in turn: for a line of a hunk it returns its kind
-- and its number in the file, before the commit for a removed line and after it otherwise
H.patch_reader = function()
  local in_hunk, old, new = false, 0, 0
  ---@param line string
  ---@return ("+"|"-"|" ")? kind
  ---@return integer? line_nr
  local read = function(line)
    local hunk_old, hunk_new = line:match("^@@ %-(%d+),?%d* %+(%d+),?%d* @@")
    if hunk_old then
      in_hunk = true
      old = tonumber(hunk_old) --[[@as integer]]
      new = tonumber(hunk_new) --[[@as integer]]
    elseif line:find("^diff ") then
      in_hunk = false
    elseif in_hunk and line:find("^[ +-]") then
      local kind = line:sub(1, 1) --[[@as "+"|"-"|" "]]
      local line_nr = kind == "-" and old or new
      old, new = kind ~= "+" and old + 1 or old, kind ~= "-" and new + 1 or new
      return kind, line_nr
    end
  end
  return read
end

-- cut to `width` display cells, wide characters count twice
H.truncate = function(text, width)
  text = vim.fn.strcharpart(text, 0, width)
  while vim.fn.strdisplaywidth(text) > width do
    text = vim.fn.strcharpart(text, 0, vim.fn.strchars(text) - 1)
  end
  return text
end

-- "<hash> <author> <date>" chunks, the author padded to `author_width`
H.commit_chunks = function(sha, author, time, author_width)
  local groups = HosakaGit.config.hash_groups
  local color = sha:match("^0+$") and "Comment" or groups[tonumber(sha:sub(1, 6), 16) % #groups + 1]
  author = H.truncate(author, author_width)
  return {
    { sha:sub(1, 8), color },
    { " " .. author .. (" "):rep(author_width - vim.fn.strdisplaywidth(author)) .. " " },
    { tostring(os.date("%Y-%m-%d", tonumber(time))), "Constant" },
  }
end

-- width of the author column, the longest author of `entries`
H.author_width = function(entries)
  local width = 0
  for _, entry in ipairs(entries) do
    width = math.max(width, vim.fn.strdisplaywidth(entry.author))
  end
  return math.min(width, HosakaGit.config.author_width)
end

-- the text of a row of `{ text, hl_group? }` chunks
H.row_text = function(chunks)
  return table.concat(vim.tbl_map(function(chunk)
    return chunk[1]
  end, chunks))
end

-- Replaces the output of a `:Git` command with `rows` of `{ text, hl_group? }` chunks,
-- `<CR>` shows the commit of the row's target
---@param targets table<integer, hosaka.git.Target> by row, none for uncommitted lines
H.render = function(data, rows, targets)
  local buf, cwd = vim.api.nvim_win_get_buf(data.win_stdout), H.cwd(data)
  H.set_rows(buf, rows)
  vim.b[buf].miniindentscope_disable = true
  vim.keymap.set("n", "<CR>", function()
    local target = targets[vim.fn.line(".")]
    if target == nil then
      return H.notify("Not committed yet")
    end
    H.show_commit(cwd, target)
  end, { buf = buf, desc = "Show commit" })
end

H.set_rows = function(buf, rows)
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.tbl_map(H.row_text, rows))
  vim.bo[buf].modifiable = false
  for row, chunks in ipairs(rows) do
    local col = 0
    for _, chunk in ipairs(chunks) do
      if chunk[2] then
        vim.api.nvim_buf_set_extmark(buf, H.ns, row - 1, col, { end_col = col + #chunk[1], hl_group = chunk[2] })
      end
      col = col + #chunk[1]
    end
  end
end

-- One entry per commit of a `git log` with `H.log_format`: `-L` adds the changed lines, `--name-only` the path
H.parse_log = function(stdout)
  local entries = {} ---@type hosaka.git.LogEntry[]
  local entry ---@type hosaka.git.LogEntry?
  local read, in_diff = H.patch_reader(), false
  for line in vim.gsplit(stdout, "\n", { plain = true }) do
    local sha, author, time, summary = line:match("^(%x+)\t([^\t]*)\t(%d+)\t(.*)$")
    local kind, line_nr = read(line)
    if sha then
      entry, in_diff = { sha = sha, author = author, time = time, summary = summary, changes = {} }, false
      entries[#entries + 1] = entry
    elseif entry == nil or line == "" then
      -- between entries
    elseif kind then
      local change = { sha = entry.sha, path = entry.path, line = line_nr, kind = kind, text = line:sub(2) }
      table.insert(entry.changes, change)
    elseif line:find("^diff ") then
      in_diff = true
    elseif in_diff then
      entry.path = line:match("^%+%+%+ b/(.*)$") or entry.path
    else
      entry.path = line -- `--name-only`
    end
  end
  return entries
end

H.render_log = function(data)
  if data.git_subcommand ~= "log" or not vim.tbl_contains(data.git_command, H.log_format) then
    return
  end
  local entries = H.parse_log(data.stdout)
  local author_width = H.author_width(entries)

  -- a line per commit, and in the line history its changed lines
  local rows, targets = {}, {} ---@type table[], hosaka.git.Target[]
  for _, entry in ipairs(entries) do
    local row = H.commit_chunks(entry.sha, entry.author, entry.time, author_width)
    rows[#rows + 1] = vim.list_extend(row, { { " " }, { entry.summary, "Comment" } })
    -- the commit opens at the file in the log of a file, at its first changed line in the line history
    local commit_row = #rows
    targets[commit_row] = { sha = entry.sha, path = entry.path }
    for _, change in ipairs(entry.changes) do
      rows[#rows + 1] = { { "  " .. change.kind .. change.text, H.change_groups[change.kind] } }
      targets[#rows] = change
      if change.kind ~= " " and targets[commit_row].line == nil then
        targets[commit_row] = change
      end
    end
  end
  H.render(data, rows, targets)
end

-- one entry per source line, with the porcelain keys ("author", "author-time", "summary", "filename", ...)
H.parse_blame = function(stdout)
  local entries, entry = {}, nil
  for line in vim.gsplit(stdout, "\n", { plain = true }) do
    if line:sub(1, 1) == "\t" then
      table.insert(entries, entry) -- the source line ends the entry
      entry = nil
    elseif entry == nil then
      -- "<sha> <line in the commit> <line now> [<lines in group>]"
      local sha, orig_line = line:match("^(%x+) (%d+)")
      entry = { sha = sha, orig_line = tonumber(orig_line) }
    else
      local key, value = line:match("^(%S+) (.*)$")
      if key then
        entry[key] = value
      end
    end
  end
  return entries
end

H.render_blame = function(data)
  if data.git_subcommand ~= "blame" or not vim.tbl_contains(data.git_command, "--line-porcelain") then
    return
  end
  local contents = data.git_command[vim.fn.index(data.git_command, "--contents") + 2]
  if contents then
    os.remove(contents)
  end
  local entries = H.parse_blame(data.stdout)
  local win, win_src = data.win_stdout, data.win_source

  -- `<CR>` shows the commit at the line
  local targets = {} ---@type table<integer, hosaka.git.Target>
  for row, entry in ipairs(entries) do
    -- with `--contents` git names the author of unsaved lines "External file (--contents)"
    entry.uncommitted = entry.sha:match("^0+$") ~= nil
    entry.author = entry.uncommitted and "Not committed" or entry.author or ""
    if not entry.uncommitted then
      targets[row] = { sha = entry.sha, path = entry.filename, line = entry.orig_line, kind = "+" }
    end
  end
  local author_width = H.author_width(entries)
  -- a block per commit: hash, author and date on its first line, the whole summary on the second,
  -- or on a virtual line below it in a block of one line. Scroll right to read a long one.
  local rows, virtual, i, header_width = {}, {}, 1, 0
  while i <= #entries do
    local entry, n = entries[i], 1
    while entries[i + n] and entries[i + n].sha == entry.sha do
      n = n + 1
    end
    local summary = not entry.uncommitted and entry.summary or nil
    for k = 1, n do
      local row = { { (n == 1 and " " or k == 1 and "┍" or k == n and "┕" or "│") .. " ", "NonText" } }
      if k == 1 then
        vim.list_extend(row, H.commit_chunks(entry.sha, entry.author, entry["author-time"], author_width))
        header_width = math.max(header_width, vim.fn.strdisplaywidth(H.row_text(row)))
        if n == 1 and summary then
          virtual[#rows + 1] = summary
        end
      elseif k == 2 and summary then
        table.insert(row, { summary, "Comment" })
      end
      rows[#rows + 1] = row
    end
    i = i + n
  end

  H.render(data, rows, targets)
  local buf, buf_src = vim.api.nvim_win_get_buf(win), vim.api.nvim_win_get_buf(win_src)
  for row, summary in pairs(virtual) do
    local virt_lines = { { { "  " .. summary, "Comment" } } }
    vim.api.nvim_buf_set_extmark(buf, H.ns, row - 1, 0, { virt_lines = virt_lines, virt_lines_overflow = "scroll" })
    vim.api.nvim_buf_set_extmark(buf_src, H.ns, row - 1, 0, { virt_lines = { { { "" } } } })
  end
  vim.bo[buf].filetype = "minigit-blame"

  -- local values only (`:setlocal`), so the windows opened from the blame get the usual options
  local wo = vim.wo[win][0]
  wo.number, wo.relativenumber, wo.statuscolumn, wo.signcolumn, wo.foldcolumn = false, false, "", "no", "0"
  wo.wrap, wo.foldenable, wo.cursorline, wo.winfixwidth = false, false, true, true
  -- `sidescrolloff` would scroll the window sideways as soon as the cursor gets near its right edge
  wo.sidescrolloff = 0
  -- `…` where a line goes on to the right, the window fits the hash, author and date and one more column for it
  wo.list, wo.listchars = true, "tab:  ,extends:…"
  vim.api.nvim_win_resize(win, HosakaGit.config.blame_width or header_width + 1, -1, {})
  H.bind_blame(win, win_src)
end

-- Scrolls the blame with its source window and keeps the cursor lines in sync,
-- closes the blame when either window closes or the source window shows another buffer.
-- note: `cursorbind` would also sync the column and scroll the blame window sideways
H.bind_blame = function(win, win_src)
  vim.api.nvim_win_set_cursor(win, { vim.api.nvim_win_get_cursor(win_src)[1], 0 })
  vim.api.nvim_win_call(win, function()
    vim.fn.winrestview({ topline = vim.fn.line("w0", win_src) })
  end)
  vim.wo[win][0].scrollbind, vim.wo[win_src][0].scrollbind = true, true
  vim.w[win].blame_source, vim.w[win_src].blame_win = win_src, win

  local buf_src = vim.api.nvim_win_get_buf(win_src)
  local group = vim.api.nvim_create_augroup("hosaka_git_blame_" .. win, { clear = true })
  local close = function()
    pcall(vim.api.nvim_del_augroup_by_id, group)
    pcall(vim.api.nvim_buf_clear_namespace, buf_src, H.ns, 0, -1)
    if vim.api.nvim_win_is_valid(win_src) then
      vim.wo[win_src][0].scrollbind, vim.w[win_src].blame_win = false, nil
    end
    pcall(vim.api.nvim_win_close, win, true)
  end
  local blame_row
  vim.api.nvim_create_autocmd("CursorMoved", {
    group = group,
    callback = function()
      local cur, row = vim.api.nvim_get_current_win(), vim.fn.line(".")
      if cur == win_src then
        pcall(vim.api.nvim_win_set_cursor, win, { row, 0 })
      elseif cur == win then
        -- another line of the blame starts at its beginning: the window scrolls back after reading a summary
        if row ~= blame_row then
          blame_row = row
          vim.api.nvim_win_set_cursor(win, { row, 0 })
        end
        pcall(vim.api.nvim_win_set_cursor, win_src, { row, vim.api.nvim_win_get_cursor(win_src)[2] })
      end
    end,
  })
  vim.api.nvim_create_autocmd(
    "WinClosed",
    { group = group, pattern = { tostring(win), tostring(win_src) }, callback = close }
  )
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    callback = function()
      if not vim.api.nvim_win_is_valid(win_src) or vim.api.nvim_win_get_buf(win_src) ~= buf_src then
        close()
      end
    end,
  })
end

H.buffer_contents = function()
  local path = vim.fn.tempname()
  vim.fn.writefile(vim.api.nvim_buf_get_lines(0, 0, -1, false), path)
  return path
end

-- `:Git` expands `%` and `#` in its arguments like `:edit` does
H.escape = function(arg)
  return (arg:gsub("[%%#]", "\\%0"))
end

-- the repository of a `:Git` command: its `-C` argument, or where it ran
H.cwd = function(data)
  local i = vim.fn.index(data.git_command, "-C")
  return i >= 0 and data.git_command[i + 2] or data.cwd
end

---@param dir string
---@return string?
H.git_root = function(dir)
  local result = vim.system({ "git", "-C", dir, "rev-parse", "--show-toplevel" }, { text = true }):wait()
  if result.code ~= 0 then
    return H.notify("Not in a Git repository", vim.log.levels.WARN)
  end
  return vim.trim(result.stdout)
end

-- The lines `from`-`to` of the current buffer as lines of its file in HEAD, `git log -L` needs those.
-- Uncommitted lines have none, so the diff of HEAD and the buffer text maps the others.
H.range_at_head = function(from, to)
  local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(0))
  if vim.bo.buftype ~= "" or path == nil then
    return H.notify("No file in this buffer", vim.log.levels.WARN)
  end
  local root = H.git_root(vim.fs.dirname(path))
  if root == nil then
    return
  end
  path = path:sub(#root + 2)
  local head = vim.system({ "git", "-C", root, "show", "HEAD:" .. path }, { text = true }):wait()
  if head.code ~= 0 then
    return H.notify("Not committed yet")
  end
  local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n") .. "\n"
  local hunks = vim.text.diff(head.stdout, text, { result_type = "indices" }) --[[@as integer[][] ]]
  local lines = {}
  for line = from, to do
    lines[#lines + 1] = H.line_at_head(hunks, line)
  end
  if #lines == 0 then
    return H.notify("Not committed yet")
  end
  return { root = root, commit = "HEAD", path = path, from = math.min(unpack(lines)), to = math.max(unpack(lines)) }
end

-- `hunks` are `{ start_head, count_head, start_buf, count_buf }`, nil for lines added since HEAD
H.line_at_head = function(hunks, line)
  local shift = 0
  for _, hunk in ipairs(hunks) do
    local count_head, start_buf, count_buf = hunk[2], hunk[3], hunk[4]
    if count_buf > 0 and line >= start_buf and line < start_buf + count_buf then
      return nil
    end
    -- the lines after a hunk move by its size change, a deletion sits after `start_buf`
    if line >= start_buf + math.max(count_buf, 1) then
      shift = shift + count_head - count_buf
    end
  end
  return line + shift
end

return HosakaGit
