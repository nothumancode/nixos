-- WSL: connect the "+ and "* registers to the Windows clipboard.
-- Only <leader>y / <leader>p (or "+y, "+p) touch it, so ordinary yanks never
-- pay for starting a Windows process.
if vim.fn.has("wsl") == 0 then return end

local clip = vim.fn.exepath("clip.exe")
if clip == "" then clip = "/mnt/c/Windows/System32/clip.exe" end
local powershell = vim.fn.exepath("powershell.exe")
if powershell == "" then powershell = "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe" end

-- clip.exe guesses the encoding of its input. It's right about ASCII, but
-- garbles text with no ASCII in it, and keeps a byte-order mark as part of the
-- text. So anything else goes through PowerShell: about half a second, but
-- exact. tmux's copies (modules/home/tmux/clipboard-copy.sh) do the same.
local set = [[[Console]::InputEncoding = [Text.UTF8Encoding]::new($false); Set-Clipboard -Value ([Console]::In.ReadToEnd())]]

local function copy(lines, regtype)
  -- Linewise lines end with "", which already ends the text with a newline.
  local text = table.concat(lines, "\r\n")
  if regtype == "V" and lines[#lines] ~= "" then text = text .. "\r\n" end
  if text:find("[\128-\255]") then
    vim.system({ powershell, "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", set }, { stdin = text })
  else
    vim.system({ clip }, { stdin = text })
  end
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
