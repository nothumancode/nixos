-- basedpyright has one interpreter per client, but two scripts in the same
-- directory can have completely different PEP 723 environments.
local M = {}

local function is_script(buf)
  return vim.bo[buf].filetype == "python" and vim.api.nvim_buf_call(buf, function()
    return vim.fn.search([[^# /// script$]], "cnw") ~= 0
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

  local function find_python()
    run({ "uv", "python", "find", "--offline", "--no-python-downloads", "--script", file }, function(result)
      local python = result.code == 0 and vim.trim(result.stdout) or nil
      -- Without a synced env, uv can return the base interpreter instead.
      if not python or not vim.uv.fs_stat(vim.fs.joinpath(vim.fs.dirname(vim.fs.dirname(python)), "pyvenv.cfg")) then
        vim.notify("No uv script environment for " .. vim.fs.basename(file) .. ". Save and :UvScriptSync to install its dependencies.", vim.log.levels.WARN)
      end
      local config = vim.deepcopy(vim.lsp.config.basedpyright)
      config.name = "basedpyright: " .. file
      config.root_dir = dir
      if python then config.settings.python = { pythonPath = python } end
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
        if client.name == "basedpyright" then
          -- A project file can acquire a script header while it's open.
          vim.lsp.buf_detach_client(buf, client.id)
        elseif sync and client.name == config.name then
          client:stop() -- Re-index even if uv updated the same env in place.
        end
      end
      vim.lsp.start(config, { bufnr = buf })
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
    configure(buf, true)
  end
end, { desc = "Install this script's declared dependencies and refresh basedpyright" })

return M
