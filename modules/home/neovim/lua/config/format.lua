-- Format on save with each ecosystem's standard formatter. Project config
-- files (.prettierrc, ruff.toml/pyproject.toml, rustfmt.toml, .editorconfig,
-- stylua.toml) are respected; these are only the defaults.
local web = { "prettierd", "prettier", stop_after_first = true }

require("conform").setup({
  formatters_by_ft = {
    nix = { "nixfmt" }, -- official Nix style (RFC 166)
    python = { "ruff_organize_imports", "ruff_format" }, -- Black-compatible
    rust = { "rustfmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
    json = web,
    jsonc = web,
    yaml = web,
    markdown = web,
    css = web,
    scss = web,
    html = web,
    graphql = web,
    toml = { "taplo" },
    lua = { "stylua" },
    -- Filetypes with no formatter above: just tidy whitespace.
    ["_"] = { "trim_whitespace", "trim_newlines" },
  },
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(buf)
    if vim.g.autoformat == false or vim.b[buf].autoformat == false then return end
    return { timeout_ms = 3000 }
  end,
})

-- gq uses the same formatters
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

local map = vim.keymap.set
map({ "n", "x" }, "<leader>cf", function() require("conform").format({ async = true }) end, { desc = "Format" })
map("n", "<leader>uf", function()
  vim.b.autoformat = vim.b.autoformat == false
  vim.notify("Format on save (buffer) " .. (vim.b.autoformat and "on" or "off"))
end, { desc = "Toggle format on save (buffer)" })
map("n", "<leader>uF", function()
  vim.g.autoformat = vim.g.autoformat == false
  vim.notify("Format on save (global) " .. (vim.g.autoformat and "on" or "off"))
end, { desc = "Toggle format on save (global)" })
