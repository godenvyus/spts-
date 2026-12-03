-- RYU Hub Loader
local URL = "https://raw.githubusercontent.com/godenvyus/spts-/main/RYU_Performance_Hub_v21_8.lua"

local ok, source = pcall(function()
    return game:HttpGet(URL)
end)

if not ok or type(source) ~= "string" or #source < 1000 then
    warn("[RYU Loader] Nao foi possivel baixar o script. Verifique o arquivo no GitHub.")
    return
end

local chunk, compileError = loadstring(source)
if not chunk then
    warn("[RYU Loader] Erro ao compilar: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(chunk)
if not ran then
    warn("[RYU Loader] Erro ao iniciar: " .. tostring(runtimeError))
end
