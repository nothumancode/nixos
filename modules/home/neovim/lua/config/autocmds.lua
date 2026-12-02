local group = vim.api.nvim_create_augroup("config", { clear = true })
local function au(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

-- Flash yanked text
au("TextYankPost", {
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Reopen files where you left off
au("BufReadPost", {
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if ft == "gitcommit" or ft == "gitrebase" or vim.b[args.buf].restored_cursor then return end
    vim.b[args.buf].restored_cursor = true
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Pick up changes made outside Neovim (git checkout, formatters, agents)
au({ "FocusGained", "TermClose", "TermLeave" }, {
  callback = function()
    if vim.o.buftype ~= "nofile" then vim.cmd.checktime() end
  end,
})

-- Keep splits even when the terminal is resized
au("VimResized", {
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})

-- Close throwaway windows with q
au("FileType", {
  pattern = { "help", "qf", "checkhealth", "gitsigns-blame" },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, silent = true, desc = "Close" })
  end,
})

-- Spell checking is on everywhere (options.lua) except read-only views and
-- terminals, where it would only flag names and output.
au("FileType", {
  pattern = { "help", "man", "qf", "checkhealth", "gitsigns-blame", "oil" },
  callback = function() vim.opt_local.spell = false end,
})
au("TermOpen", {
  callback = function() vim.opt_local.spell = false end,
})

-- Create missing parent directories on save
au("BufWritePre", {
  callback = function(args)
    if args.match:match("^%w%w+:[\\/][\\/]") then return end -- URLs such as oil://
    local file = vim.uv.fs_realpath(args.match) or args.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})
