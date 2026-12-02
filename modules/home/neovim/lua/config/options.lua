local o = vim.opt

-- Interface
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = true -- soft wrap long lines at word boundaries (linebreak)
o.linebreak = true
o.breakindent = true
o.showmode = false -- the statusline shows the mode
o.laststatus = 3 -- one statusline for all windows
o.pumheight = 12
o.winborder = "rounded"
o.fillchars = { eob = " ", fold = " ", foldopen = "▾", foldclose = "▸", foldsep = " " }
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.mouse = "a"
o.confirm = true -- ask instead of failing on :q with unsaved changes
o.shortmess:append("I")

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.shiftround = true
o.virtualedit = "block"
o.undofile = true -- undo history survives restarts
o.ignorecase = true
o.smartcase = true
o.inccommand = "split" -- live preview of :s
o.updatetime = 250
o.timeoutlen = 400
o.spell = true -- in code, treesitter limits it to comments and strings
o.spelllang = { "en" }
o.spelloptions = "camel"
o.diffopt:append("algorithm:histogram")
o.grepprg = "rg --vimgrep --smart-case"
o.grepformat = "%f:%l:%c:%m"

-- Folding: treesitter supplies the folds; everything starts open (zc/zo/za).
o.foldlevel = 99
o.foldlevelstart = 99
o.foldtext = ""
