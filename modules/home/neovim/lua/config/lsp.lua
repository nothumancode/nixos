-- Language servers. Defaults come from nvim-lspconfig; only overrides are here.
-- Built-in keys: K hover, grn rename, gra code action, grr references,
-- gri implementation, grt type definition, gO symbols, [d / ]d diagnostics.

local sev = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, source = "if_many", prefix = "●" },
  float = { source = "if_many" },
  signs = {
    text = { [sev.ERROR] = "●", [sev.WARN] = "●", [sev.INFO] = "●", [sev.HINT] = "●" },
    numhl = {
      [sev.ERROR] = "DiagnosticSignError",
      [sev.WARN] = "DiagnosticSignWarn",
      [sev.INFO] = "DiagnosticSignInfo",
      [sev.HINT] = "DiagnosticSignHint",
    },
  },
})

vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

-- Nix: completion for NixOS and Home Manager options, read from this flake.
local flake = ('(builtins.getFlake "%s")'):format(vim.g.nix_flake)
local system = ("%s.nixosConfigurations.%s"):format(flake, vim.g.nix_host)
vim.lsp.config("nixd", {
  settings = {
    nixd = {
      nixpkgs = { expr = ("import %s.inputs.nixpkgs { }"):format(flake) },
      formatting = { command = { "nixfmt" } },
      options = {
        nixos = { expr = system .. ".options" },
        home_manager = { expr = system .. ".options.home-manager.users.type.getSubOptions [ ]" },
      },
    },
  },
})

-- TypeScript/JavaScript; uses the project's own TypeScript when present.
vim.lsp.config("vtsls", {
  settings = {
    vtsls = { autoUseWorkspaceTsdk = true },
    typescript = {
      updateImportsOnFileMove = { enabled = "always" },
      inlayHints = {
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        enumMemberValues = { enabled = true },
      },
    },
    javascript = {
      updateImportsOnFileMove = { enabled = "always" },
      inlayHints = {
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        enumMemberValues = { enabled = true },
      },
    },
  },
})

-- Python: basedpyright for types (at pyright's "standard" strictness), ruff for lint.
vim.lsp.config("basedpyright", {
  settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
})

-- Rust: lint with clippy when the project's toolchain has it.
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = vim.fn.executable("cargo-clippy") == 1 and "clippy" or "check" },
    },
  },
})

-- JSON/YAML: schemas for package.json, tsconfig, GitHub workflows, etc.
vim.lsp.config("jsonls", {
  settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
})
vim.lsp.config("yamlls", {
  settings = { yaml = { schemaStore = { enable = false, url = "" }, schemas = require("schemastore").yaml.schemas() } },
})

-- Lua: know about Neovim's API unless the project has its own .luarc.json.
vim.lsp.config("lua_ls", {
  on_init = function(client)
    local folder = client.workspace_folders and client.workspace_folders[1]
    if folder and (vim.uv.fs_stat(folder.name .. "/.luarc.json") or vim.uv.fs_stat(folder.name .. "/.luarc.jsonc")) then
      return
    end
    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
      runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    })
  end,
  settings = { Lua = { hint = { enable = true } } },
})

vim.lsp.enable({
  "nixd",
  "vtsls",
  "eslint",
  "jsonls",
  "yamlls",
  "basedpyright",
  "ruff",
  "rust_analyzer",
  "bashls",
  "taplo",
  "lua_ls",
})

-- Inlay hints for every server that offers them (<leader>uh toggles per buffer).
vim.lsp.inlay_hint.enable(true)

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config_lsp", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then return end
    local fzf = require("fzf-lua")
    local function map(lhs, rhs, desc, mode) vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf, desc = desc }) end

    map("gd", fzf.lsp_definitions, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("grr", fzf.lsp_references, "References")
    map("gri", fzf.lsp_implementations, "Implementations")
    map("grt", fzf.lsp_typedefs, "Type definition")
    map("gO", fzf.lsp_document_symbols, "Document symbols")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
    map("<leader>cr", vim.lsp.buf.rename, "Rename")

    -- Let basedpyright answer hover; ruff's hover is sparse.
    if client.name == "ruff" then client.server_capabilities.hoverProvider = false end

    -- Highlight other uses of the symbol under the cursor.
    if client:supports_method("textDocument/documentHighlight", buf) then
      local hl = vim.api.nvim_create_augroup("config_lsp_highlight_" .. buf, { clear = true })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        group = hl,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
        group = hl,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})
