Log("start of ontouch", "ontouch", "ontouch.lua")
if not M.busy then
    Log("not busy")
    M.busy = true
    M.Main()
    Log("run main function")
else
    Log("busy, didn't open menu")
end
