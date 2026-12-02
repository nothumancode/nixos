-- Parsers are installed by Nix (see default.nix); nothing is downloaded here.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("config_treesitter", { clear = true }),
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then return end
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- Auto-close and auto-rename HTML/JSX tags
require("nvim-ts-autotag").setup()
