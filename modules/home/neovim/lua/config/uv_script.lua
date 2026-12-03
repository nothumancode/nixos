-- basedpyright has one interpreter per client, but two scripts in the same
-- directory can have completely different PEP 723 environments.
local M = {}

local function is_script(buf)
  return vim.bo[buf].filetype == "python" and vim.api.nvim_buf_call(buf, function()
    return vim.fn.search([[\C^# /// script$]], "cnw") ~= 0
  end)
end

local function configure(buf, sync)
  local file = vim.api.nvim_buf_get_name(buf)
  local dir = vim.fs.dirname(file)
  -- Only the most recent lookup/sync should attach a server to this buffer.
  local request = (vim.b[buf].uv_script_request or 0) + 1
  vim.b[buf].uv_script_request = request
  local function run(args, done)
    vim.system(args, { cwd = dir, text = true }, vim.schedule_wrap(function(result)
      if vim.api.nvim_buf_is_loaded(buf) and vim.api.nvim_buf_get_name(buf) == file
        and vim.b[buf].uv_script_request == request and is_script(buf) then
        done(result)
      end
    end))
  end

  local function attach(python)
    local config = vim.deepcopy(vim.lsp.config.basedpyright)
    config.name = "basedpyright: " .. file
    -- Single-file mode: a surrounding pyrightconfig.json can specify a
    -- project venv that would otherwise take precedence over pythonPath.
    config.root_dir = nil
    if python then config.settings.python = { pythonPath = python } end
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
      if client.name == "basedpyright" then
        -- A project file can acquire a script header while it's open.
        vim.lsp.buf_detach_client(buf, client.id)
      elseif client.name == config.name then
        client.settings.python = config.settings.python
        client:notify("workspace/didChangeConfiguration", { settings = client.settings })
        return
      end
    end
    vim.lsp.start(config, { bufnr = buf })
  end

  local function find_python()
    run({ "uv", "python", "find", "--offline", "--no-python-downloads", "--script", file }, function(result)
      local python = result.code == 0 and vim.trim(result.stdout) or nil
      run({ "uv", "cache", "dir" }, function(cache)
        -- Before the first sync, uv may return the surrounding project's
        -- .venv instead of a cached script env. Use only its base Python.
        if not python or cache.code ~= 0 or not vim.fs.relpath(vim.trim(cache.stdout), python) then
          vim.notify("No uv environment for " .. vim.fs.basename(file) .. ". Save and :UvScriptSync to install its dependencies.", vim.log.levels.WARN)
          python = python and vim.uv.fs_realpath(python)
        elseif sync then
          vim.notify("uv dependencies synced for " .. vim.fs.basename(file))
        end
        attach(python)
      end)
    end)
  end

  if sync then
    run({ "uv", "sync", "--script", file }, function(result)
      if result.code ~= 0 then
        vim.notify("uv sync: " .. vim.trim(result.stderr), vim.log.levels.ERROR)
        return
      end
      find_python()
    end)
  else
    find_python()
  end
end

function M.root_dir(buf, on_dir)
  if is_script(buf) and vim.fn.executable("uv") == 1 and vim.fn.filereadable(vim.api.nvim_buf_get_name(buf)) == 1 then
    configure(buf, false)
  else
    on_dir(nil) -- Let nvim-lspconfig's normal project root markers apply.
  end
end

vim.api.nvim_create_user_command("UvScriptSync", function()
  local buf = vim.api.nvim_get_current_buf()
  if not is_script(buf) or vim.bo[buf].modified or vim.fn.filereadable(vim.api.nvim_buf_get_name(buf)) == 0 then
    vim.notify(":UvScriptSync needs a saved Python file with a # /// script header", vim.log.levels.WARN)
  elseif vim.fn.executable("uv") == 0 then
    vim.notify("uv is not on Neovim's PATH", vim.log.levels.ERROR)
  else
    vim.notify("Syncing uv dependencies for " .. vim.fs.basename(vim.api.nvim_buf_get_name(buf)) .. "…")
    configure(buf, true)
  end
end, { desc = "Install this script's declared dependencies and refresh basedpyright" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(args)
    vim.keymap.set("n", "<leader>cs", "<cmd>UvScriptSync<cr>", {
      buffer = args.buf,
      desc = "Sync uv script dependencies",
    })
  end,
})

return M
