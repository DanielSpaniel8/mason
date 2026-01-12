---@diagnostic disable: deprecated
---Slick: load and run lua files from disk

---File path to use for Slick
SLICKFILE = "/ExternalFiles/slickfile.lua"

SLICKASSETS = {}

---Load and run the slickfile
---@param do_pcall? boolean Should slick pcall your file content?
function Slick(do_pcall)
    if Game.CurrentLevelName() == "menu" then
        return
    end
    local file = io.open(SLICKFILE, "r")
    if not file then
        local wfile = io.open(SLICKFILE, "w")
        if wfile then
            wfile:close()
        end
        file = io.open(SLICKFILE, "r")
    end
    if file then
        local content = file:read("*all")
        if Thread then
            Async(function()
                local f, error_message = loadstring(content)
                SLICKFUNC = f
                if error_message then
                    if Debug then
                        Debug.Error("slickfile", "slick loadstring error", error_message)
                    end
                end
            end)
        else
            SLICKFUNC = loadstring(content)
        end
    elseif Debug then
        Debug.Error("slickfile", "slickfile error", "slickfile could not be made")
    end
    Program.Wait(0.1)
    if SLICKFUNC == nil then
        if Debug then
            Debug.Error("slickfile", "slickfile error", "didn't load slickfile")
        else
            Game.ShowNotification("didn't load slickfile")
        end
        return
    end
    if do_pcall then
        local success, error = pcall(SLICKFUNC)
        error = error or "unknown error"
        if not success then
            if Debug then
                Debug.Error("slickfile", "slickfunc error", error)
            else
                Game.ShowNotification("slick:" .. tostring(error))
            end
        end
    else
        SLICKFUNC()
    end
end

---Watch slickfile for changes, then run slick or restart
---Runs asynchronously if Thread library is present
---@param restart? boolean
---@param do_pcall? boolean
function SlickWatch(restart, do_pcall)
    if Game.CurrentLevelName() == "menu" then
        return
    end
    if Thread then
        Async(function()
            Slick(do_pcall)
        end)
    else
        Slick(do_pcall)
    end
    restart = restart or false
    do_pcall = do_pcall or false
    local file = io.open(SLICKFILE, "r")
    if not file then
        return
    end
    local content = file:read("*all")
    file:close()
    local function watch()
        Program.SetKeepActive(true)
        while true do
            Program.Wait(0.5)
            local new_file = io.open(SLICKFILE, "r")
            if not new_file then
                return
            end
            local new_content = new_file:read("*all")
            new_file:close()
            if new_content ~= content then
                content = new_content
                if restart then
                    Game.EnterPortal(Game.CurrentLevelName())
                else
                    -- Slick(do_pcall)
                    if Thread then
                        Async(function()
                            Slick(do_pcall)
                        end)
                    else
                        Slick(do_pcall)
                    end
                end
            end
        end
    end
    if Thread then
        Async(watch)
    else
        watch()
    end
end

function SlickAssets()
    local originals = {}
    local assets_dir = "/ExternalFiles/assets/resources"
    for path in fs.dir(assets_dir) do
        if path ~= "." and path ~= ".." then
            local f = io.open(assets_dir .. "/" .. path)
            if f ~= nil then
                originals[path] = f:read("*all")
                f:close()
            end
        end
    end
    local function watch()
        Program.SetKeepActive(true)
        while true do
            Program.Wait(0.5)
            for path in fs.dir(assets_dir) do
                local f = io.open(assets_dir .. "/" .. path)
                if f ~= nil and f:read("*all") ~= originals[path] then
                    Game.EnterPortal(Game.CurrentLevelName())
                end
            end
        end
    end
    if Thread then
        Async(watch)
    else
        watch()
    end
end
