-- General keymaps. Plugin and LSP keymaps live next to their setup.
-- Press <Space> and wait to see everything under the leader key.
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map({ "n", "i", "x" }, "<C-s>", "<cmd>write<cr><esc>", { desc = "Save" })
map("n", "<leader>q", "<cmd>confirm qall<cr>", { desc = "Quit all" })

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Lines
map("x", "J", ":move '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("x", "K", ":move '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

-- System (Windows) clipboard; plain y/p stay inside Neovim
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to end of line to system clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

-- Buffers ([b and ]b cycle them)
map("n", "<leader>bd", function() require("mini.bufremove").delete() end, { desc = "Delete buffer" })
map("n", "<leader>bo", "<cmd>%bdelete|edit#|bdelete#<cr>", { desc = "Delete other buffers" })

-- Diagnostics ([d and ]d jump between them)
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

-- Toggles
local function toggle(name, get, set)
  return function()
    local value = not get()
    set(value)
    vim.notify(name .. (value and " on" or " off"))
  end
end
map("n", "<leader>uw", toggle("Wrap", function() return vim.wo.wrap end, function(v) vim.wo.wrap = v end), { desc = "Toggle wrap" })
map("n", "<leader>us", toggle("Spell", function() return vim.wo.spell end, function(v) vim.wo.spell = v end), { desc = "Toggle spell" })
map("n", "<leader>un", toggle("Relative numbers", function() return vim.wo.relativenumber end, function(v) vim.wo.relativenumber = v end), { desc = "Toggle relative numbers" })
map("n", "<leader>ud", toggle("Diagnostics", vim.diagnostic.is_enabled, vim.diagnostic.enable), { desc = "Toggle diagnostics" })
map("n", "<leader>uh", toggle("Inlay hints", function() return vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }) end, function(v) vim.lsp.inlay_hint.enable(v, { bufnr = 0 }) end), { desc = "Toggle inlay hints" })
