-- Completion (blink.cmp)
--
--   The first item is preselected and previewed inline as ghost text.
--   <Tab>      accept it (or jump to the next snippet field)
--   <C-y>      accept (Vim's classic key)
--   <C-n/p>    next / previous item (also <Up>/<Down>)
--   <C-Space>  open the menu, or toggle docs
--   <C-e>      dismiss
--   <C-k>      toggle signature help
--   <Enter> always inserts a newline, so it never accepts by accident.
local nerd = vim.g.nerd_font

require("blink.cmp").setup({
  keymap = {
    preset = "super-tab",
    ["<C-y>"] = { "select_and_accept", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    list = { selection = { preselect = true, auto_insert = false } },
    accept = { auto_brackets = { enabled = true } },
    ghost_text = { enabled = true, show_with_menu = true },
    menu = {
      border = "rounded",
      scrollbar = false,
      draw = {
        treesitter = { "lsp" },
        columns = nerd and { { "kind_icon" }, { "label", "label_description", gap = 1 } }
          or { { "label", "label_description", gap = 1 }, { "kind" } },
      },
    },
    documentation = { auto_show = true, auto_show_delay_ms = 250, window = { border = "rounded" } },
  },
  signature = { enabled = true, window = { border = "rounded" } },
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})
