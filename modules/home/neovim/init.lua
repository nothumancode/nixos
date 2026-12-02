-- Entry point. Nix prepends vim.g.nerd_font and vim.g.nix_* above this file.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.clipboard")
require("config.tmux")

vim.cmd.colorscheme("geist")

require("config.treesitter")
require("config.ui")
require("config.completion")
require("config.lsp")
require("config.format")
