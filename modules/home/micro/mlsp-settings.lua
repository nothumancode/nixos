

-- Added by modules/home/micro/default.nix: native language servers only, by store
-- path so that a project's older tsc on PATH can't replace TypeScript 7's.

languageServer.nilServer.cmd = "@nil@"

languageServer.ty = setmetatable({
    shortName = "ty",
    cmd = "@ty@",
    args = {"server"},
    filetypes = {"python"}
}, defaultLanguageServerOptions)

languageServer.tsc = setmetatable({
    shortName = "tsc",
    cmd = "@tsc@",
    args = {"--lsp", "--stdio"},
    filetypes = {"typescript", "javascript"}
}, defaultLanguageServerOptions)

settings.tabAutocomplete = true

settings.autostart = {
    nix = { languageServer.nilServer },
    python = { languageServer.ty },
    typescript = { languageServer.tsc },
    javascript = { languageServer.tsc },
}

for filetype, servers in pairs(settings.autostart) do
    settings.defaultLanguageServer[filetype] = servers[1]
end

settings.showDiagnostics = {
    error = true,
    warning = true,
    information = false,
    hint = false
}
