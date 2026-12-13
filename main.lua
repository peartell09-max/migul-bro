-- MIGUL PRO – Bounty Hunter Loader
local url = "https://raw.githubusercontent.com/USERNAME/migul-pro/main/ui.lua"
local ok, src = pcall(function() return game:HttpGet(migulpro) end)
if ok and src then
    local fn, err = loadstring(src)
    if fn then
        local success, e = pcall(fn)
        if not success then warn("[MIGUL PRO] Runtime error: " .. tostring(e)) end
    else
        warn("[MIGUL PRO] Compile error: " .. tostring(err))
    end
else
    warn("[MIGUL PRO] Không tải được UI từ GitHub")
end
