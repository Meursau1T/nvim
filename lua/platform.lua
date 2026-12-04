-- 平台检测与双端路径（Windows / macOS 共用一份配置）
local is_windows = vim.fn.has("win32") == 1
local home = vim.uv.os_homedir()

local M = {}

M.is_windows = is_windows
M.is_macos = vim.fn.has("macunix") == 1

-- fnm 的 default 别名目录，跟随 fnm 切换的 node 版本，换版本无需改配置
M.fnm_dir = is_windows
    and home .. "/AppData/Roaming/fnm/aliases/default"
    or home .. "/.local/share/fnm/aliases/default"

M.path_sep = is_windows and ";" or ":"

M.node_path_entry = M.fnm_dir .. (is_windows and "" or "/bin")
M.node_bin = M.fnm_dir .. (is_windows and "/node.exe" or "/bin/node")
M.ts_server_cmd = M.fnm_dir .. (is_windows and "/typescript-language-server.cmd" or "/bin/typescript-language-server")
M.npm_global_modules = M.fnm_dir .. (is_windows and "/node_modules" or "/lib/node_modules")

return M
