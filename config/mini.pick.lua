local minipick = require("mini.pick")

minipick.setup({
  mappings = {
    -- choosing marked items will send them to quickfix list
    choose_marked = "<C-q>",
  },
  source = {
    -- with nothing marked, choose all matches instead (e.g. the filtered files)
    choose_marked = function(items, opts)
      if #items == 0 then
        items = (minipick.get_picker_matches() or {}).all or {}
      end
      return minipick.default_choose_marked(items, opts)
    end,
  },
  window = {
    config = function()
      -- centered on screen
      local height = math.floor(0.618 * vim.o.lines)
      local width = math.floor(0.618 * vim.o.columns)
      return {
        anchor = "NW",
        height = height,
        width = width,
        row = math.floor(0.5 * (vim.o.lines - height)),
        col = math.floor(0.5 * (vim.o.columns - width)),
      }
    end,
  },
})

-- same as default buf_lines picker but with treesitter highlight preserved
local pick_buffer_lines = function(buffer, items, query, opts)
  if items == nil or #items == 0 or not items[1].bufnr then
    return
  end

  minipick.default_show(buffer, items, query, opts)

  local ns = vim.api.nvim_create_namespace("pick_buffer_syntax_highlight")
  vim.api.nvim_buf_clear_namespace(buffer, ns, 0, -1)

  -- assume all items come from the same buffer
  local bufnr = items[1].bufnr

  local filetype = vim.bo[bufnr].filetype
  local has_lang, lang = pcall(vim.treesitter.language.get_lang, filetype)
  if not has_lang then
    lang = filetype
  end

  -- parse the buffer to get the syntax tree
  local parser = vim.treesitter.get_parser(bufnr, lang)
  if not parser then
    vim.notify("Failed to get Treesitter parser for language: " .. lang, vim.log.levels.ERROR)
    return
  end
  local tree = parser:parse()[1]
  local root = tree:root()

  -- get the highlight query for the language
  local ts_query = vim.treesitter.query.get(lang, "highlights")
  if not ts_query then
    return
  end

  -- build a mapping from original line numbers to picker buffer line indices
  local line_num_to_picker_line = {}
  local prefix_lengths = {}

  local total_lines = vim.api.nvim_buf_line_count(buffer)
  for line = 1, total_lines do
    local display_line = vim.api.nvim_buf_get_lines(buffer, line - 1, line, false)[1] or ""

    -- match the line number prefix added by default_show
    local prefix_pattern = "^(%s*(%d+)%s*│)"
    local prefix_start, prefix_end, prefix, line_str = display_line:find(prefix_pattern)
    local prefix_length = prefix_end or 0
    local line_number = tonumber(line_str)
    if line_number then
      line_num_to_picker_line[line_number - 1] = line - 1
      prefix_lengths[line_number - 1] = prefix_length
    end
  end

  -- determine the range of lines to process
  local min_line, max_line = math.huge, -math.huge
  for line_number, _ in pairs(line_num_to_picker_line) do
    if line_number < min_line then
      min_line = line_number
    end
    if line_number > max_line then
      max_line = line_number
    end
  end

  if min_line == math.huge or max_line == -math.huge then
    return
  end

  local start_line = min_line
  local end_line = max_line + 1 -- end_line is exclusive

  -- todo: exclude the `query` from being highlighted, otherwise can't see the fuzzy matches

  -- iterate over all captures in range
  for id, node in ts_query:iter_captures(root, bufnr, start_line, end_line) do
    local hl = ts_query.captures[id] -- name of the capture
    if hl then
      local sr, sc, er, ec = node:range()

      -- apply highlights for each line the node spans
      for line = sr, er do
        local picker_line = line_num_to_picker_line[line]
        if picker_line then
          local prefix_length = prefix_lengths[line] or 0
          local start_col = (line == sr) and (sc + prefix_length) or prefix_length
          local end_col = (line == er) and (ec + prefix_length) or -1
          vim.hl.range(buffer, ns, "@" .. hl, { picker_line, start_col }, { picker_line, end_col })
        end
      end
    end
  end
end

minipick.registry.buf_lines_current = function()
  return require("mini.extra").pickers.buf_lines(
    { scope = "current", preserve_order = true },
    { source = { show = pick_buffer_lines } }
  )
end

minipick.registry.sessions = function()
  return require("mini.sessions").select()
end

minipick.registry.projects = function()
  local cwd = vim.fn.expand("~/Code")
  local choose = function(item)
    vim.schedule(function()
      MiniPick.builtin.files(nil, { source = { cwd = item.path } })
    end)
  end
  return require("mini.extra").pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
end

-- same as default buffers picker but with extra key mappings
minipick.registry.open_buffers = function()
  -- deletes the current buffer, or all marked buffers
  local delete_buffers = function()
    local matches = minipick.get_picker_matches()
    if matches == nil or matches.current == nil then
      return
    end
    for _, buffer in ipairs(#matches.marked > 0 and matches.marked or { matches.current }) do
      local ok, err = pcall(vim.cmd.bdelete, buffer.bufnr)
      if not ok then
        vim.notify(err, vim.log.levels.ERROR)
      end
    end
    -- drop deleted buffers from the items, the picker keeps the query and the cursor position
    minipick.set_picker_items(vim.tbl_filter(function(item)
      return vim.fn.buflisted(item.bufnr) == 1
    end, minipick.get_picker_items() or {}))
  end

  return minipick.builtin.buffers(nil, {
    mappings = {
      delete_buffer = { char = "<C-d>", func = delete_buffers },
    },
  })
end

-- deletes selected or marked plugins (<C-x> to mark)
minipick.registry.delete_plugins = function()
  local delete = function(items)
    local names = vim.tbl_map(function(item)
      return item.name
    end, items)
    if #names > 0 and vim.fn.confirm("Delete " .. table.concat(names, ", ") .. "?", "&Yes\n&No", 2) == 1 then
      vim.pack.del(names, { force = true })
    end
  end

  -- lockfile as it was before startup, see `init.lua`
  local lock = Config.pack_lock

  return minipick.start({
    source = {
      name = "Delete plugin",
      items = vim.tbl_map(function(plugin)
        local name = plugin.spec.name
        -- not loaded: not loaded yet (e.g. filetype specific)
        -- not used: also not in the lockfile, e.g. removed on another machine
        local state = plugin.active and "" or (lock and not lock[name]) and " (not used)" or " (not loaded)"
        return { text = name .. state, name = name, path = plugin.path }
      end, vim.pack.get(nil, { info = false })),
      choose = function(item)
        local marked = minipick.get_picker_matches().marked
        local items = #marked > 0 and marked or { item }
        vim.schedule(function()
          delete(items)
        end)
      end,
      choose_marked = function(marked)
        vim.schedule(function()
          delete(marked)
        end)
      end,
    },
  })
end
