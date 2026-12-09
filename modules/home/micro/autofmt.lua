VERSION = "1.0.0"

-- Formats the file after every save with micro-format, then reloads it as an
-- undoable change. Turn it off for a buffer with `set autofmt.onsave off`;
-- `format` formats on demand.

local micro = import("micro")
local config = import("micro/config")
local shell = import("micro/shell")

local function format(bp)
    local buf = bp.Buf
    if buf.Path == "" then
        return
    end
    local output, err = shell.ExecCommand("@microFormat@", buf:FileType(), buf.AbsPath)
    if err ~= nil then
        local firstLine = output:match("[^\n]+") or err:Error()
        micro.InfoBar():Error("format: " .. firstLine)
        return
    end
    buf:ReOpen()
end

function preinit()
    config.RegisterCommonOption("autofmt", "onsave", true)
end

function init()
    config.MakeCommand("format", format, config.NoComplete)
end

function onSave(bp)
    if bp.Buf.Settings["autofmt.onsave"] then
        format(bp)
    end
end
