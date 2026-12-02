-- WSL: connect the "+ and "* registers to the Windows clipboard.
-- Only <leader>y / <leader>p (or "+y, "+p) touch it, so ordinary yanks never
-- pay for starting a Windows process.
if vim.fn.has("wsl") == 0 then return end

local clip = vim.fn.exepath("clip.exe")
if clip == "" then clip = "/mnt/c/Windows/System32/clip.exe" end
local powershell = vim.fn.exepath("powershell.exe")
if powershell == "" then powershell = "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe" end

-- clip.exe reads UTF-16 reliably only with a byte-order mark.
local function copy(lines, regtype)
  local text = table.concat(lines, "\r\n") .. (regtype == "V" and "\r\n" or "")
  vim.system({ clip }, { stdin = "\255\254" .. (vim.iconv(text, "utf-8", "utf-16le") or text) })
end

local get = [[[Console]::OutputEncoding = [Text.Encoding]::UTF8; $c = Get-Clipboard -Raw; if ($c) { [Console]::Out.Write($c) }]]

local function paste()
  local out = vim.system({ powershell, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", get }, { text = true }):wait()
  local text = (out.stdout or ""):gsub("\r", "")
  local lines = vim.split(text, "\n", { plain = true })
  if #lines > 1 and lines[#lines] == "" then
    table.remove(lines)
    return { lines, "V" }
  end
  return { lines, "v" }
end

vim.g.clipboard = {
  name = "wsl",
  copy = { ["+"] = copy, ["*"] = copy },
  paste = { ["+"] = paste, ["*"] = paste },
}
