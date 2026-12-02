-- <C-h/j/k/l> move between windows. Inside tmux they treat Neovim windows and
-- tmux panes as one grid: at the edge of Neovim, the same key moves on to the
-- tmux pane beyond it, unless there's none that way or the tmux window is
-- zoomed.
--
-- tmux sends these keys to Neovim, instead of moving between panes itself,
-- while the pane's @pane-is-vim option is set. Neovim sets it for as long as
-- it runs. The tmux side is in modules/home/tmux.
local map = vim.keymap.set
local pane = vim.env.TMUX and vim.env.TMUX_PANE

local direction = { h = "L", j = "D", k = "U", l = "R" }
local edge = { h = "pane_at_left", j = "pane_at_bottom", k = "pane_at_top", l = "pane_at_right" }

local function navigate(key)
  local win = vim.api.nvim_get_current_win()
  vim.cmd.wincmd(key)
  if not pane or vim.api.nvim_get_current_win() ~= win then return end
  vim.system({
    "tmux", "if-shell", "-F", "-t", pane,
    "#{||:#{" .. edge[key] .. "},#{window_zoomed_flag}}",
    "", "select-pane -t " .. pane .. " -" .. direction[key],
  })
end

map("n", "<C-h>", function() navigate("h") end, { desc = "Window left" })
map("n", "<C-j>", function() navigate("j") end, { desc = "Window down" })
map("n", "<C-k>", function() navigate("k") end, { desc = "Window up" })
map("n", "<C-l>", function() navigate("l") end, { desc = "Window right" })

if not pane then return end

local function mark(on)
  local option = on and { "@pane-is-vim", "1" } or { "-u", "@pane-is-vim" }
  return vim.system(vim.list_extend({ "tmux", "set-option", "-p", "-t", pane }, option))
end

mark(true)
local group = vim.api.nvim_create_augroup("tmux", { clear = true })
vim.api.nvim_create_autocmd("VimResume", { group = group, callback = function() mark(true) end })
vim.api.nvim_create_autocmd({ "VimSuspend", "VimLeavePre" }, {
  group = group,
  callback = function() mark(false):wait(500) end,
})
