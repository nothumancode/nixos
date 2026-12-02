local nerd = vim.g.nerd_font
local map = vim.keymap.set

-- mini.nvim: small, independent modules ------------------------------------
require("mini.icons").setup({ style = nerd and "glyph" or "ascii" })
require("mini.statusline").setup({ use_icons = nerd })
require("mini.pairs").setup() -- close brackets and quotes
require("mini.surround").setup() -- sa)/sd"/sr"' : add, delete, replace surroundings
require("mini.ai").setup({ n_lines = 500 }) -- more text objects: a/i + q (quote), f (call), a (argument)
require("mini.bufremove").setup()

local indentscope = require("mini.indentscope")
indentscope.setup({
  symbol = "│",
  draw = { delay = 50, animation = indentscope.gen_animation.none() },
  options = { try_as_border = true },
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "help", "man", "oil", "fzf", "checkhealth", "qf" },
  callback = function(args) vim.b[args.buf].miniindentscope_disable = true end,
})

local hipatterns = require("mini.hipatterns")
hipatterns.setup({
  highlighters = {
    fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
    hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
    todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
    note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
    hex_color = hipatterns.gen_highlighter.hex_color(),
  },
})

-- Fuzzy finder (fzf) ---------------------------------------------------------
local fzf = require("fzf-lua")
fzf.setup({
  fzf_colors = true, -- follow the colorscheme
  winopts = { height = 0.85, width = 0.85, preview = { horizontal = "right:55%" } },
  defaults = { file_icons = nerd and "mini" or false, git_icons = nerd, formatter = "path.filename_first" },
})
fzf.register_ui_select() -- code actions and other pickers use fzf too

map("n", "<leader><space>", fzf.files, { desc = "Find files" })
map("n", "<leader>/", fzf.live_grep, { desc = "Grep" })
map("n", "<leader>,", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>ff", fzf.files, { desc = "Files" })
map("n", "<leader>fg", fzf.live_grep, { desc = "Grep" })
map("n", "<leader>fw", fzf.grep_cword, { desc = "Grep word under cursor" })
map("x", "<leader>fw", fzf.grep_visual, { desc = "Grep selection" })
map("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fh", fzf.helptags, { desc = "Help" })
map("n", "<leader>fk", fzf.keymaps, { desc = "Keymaps" })
map("n", "<leader>fc", fzf.commands, { desc = "Commands" })
map("n", "<leader>fd", fzf.diagnostics_document, { desc = "Diagnostics (buffer)" })
map("n", "<leader>fD", fzf.diagnostics_workspace, { desc = "Diagnostics (workspace)" })
map("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Symbols (buffer)" })
map("n", "<leader>fS", fzf.lsp_live_workspace_symbols, { desc = "Symbols (workspace)" })
map("n", "<leader>f.", fzf.resume, { desc = "Resume last picker" })
map("n", "<leader>gf", fzf.git_status, { desc = "Changed files" })
map("n", "<leader>gl", fzf.git_commits, { desc = "Log" })
map("n", "<leader>gL", fzf.git_bcommits, { desc = "Log (buffer)" })

-- Git signs and hunks ---------------------------------------------------------
require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "▁" },
    topdelete = { text = "▔" },
    changedelete = { text = "▎" },
    untracked = { text = "┆" },
  },
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function m(mode, lhs, rhs, desc) map(mode, lhs, rhs, { buffer = buf, desc = desc }) end
    m("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
    m("n", "[h", function() gs.nav_hunk("prev") end, "Previous hunk")
    m("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
    m("x", "<leader>gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage lines")
    m("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
    m("x", "<leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset lines")
    m("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
    m("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
    m("n", "<leader>gp", gs.preview_hunk_inline, "Preview hunk")
    m("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
    m("n", "<leader>gB", gs.toggle_current_line_blame, "Toggle inline blame")
    m("n", "<leader>gd", gs.diffthis, "Diff against index")
    m({ "o", "x" }, "ih", gs.select_hunk, "Hunk")
  end,
})

-- File explorer: edit directories like buffers (rename = edit the line, :w) ---
require("oil").setup({
  default_file_explorer = true,
  columns = nerd and { "icon" } or {},
  view_options = { show_hidden = true },
  keymaps = {
    ["q"] = "actions.close",
    ["<C-h>"] = false, -- keep window navigation
    ["<C-l>"] = false,
    ["<C-r>"] = "actions.refresh",
  },
})
map("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })

-- Keymap hints ----------------------------------------------------------------
require("which-key").setup({
  preset = "helix",
  icons = { mappings = nerd },
  spec = {
    { "<leader>b", group = "buffer" },
    { "<leader>c", group = "code" },
    { "<leader>f", group = "find" },
    { "<leader>g", group = "git" },
    { "<leader>u", group = "toggle" },
    { "gr", group = "lsp" },
    { "[", group = "previous" },
    { "]", group = "next" },
  },
})
