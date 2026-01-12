---Thread: Asynchronous library
Thread = {}

---Start a new thread
---@param func function
---@return integer id
---@return SceneObject thread_obj
function Thread.New(func)
    local id = 1
    local tick = 1
    while Scene.Find("thread#" .. id) ~= nil do
        id = id + 1
        if tick == 500 then
            tick = 1
            Program.Wait(0.01)
        end
    end
    local thread_obj = Scene.CreateObject("thread_obj", "thread#" .. id)
    thread_obj:setAlwaysActive(true)
    thread_obj.func = func
    return id, thread_obj
end

---Kill a thread with the given id
---Returns false if the thread did not exist, true otherwise
---Thread.Kill doesn't seem to work
---@param id integer
---@return boolean
function Thread.Kill(id)
    local thread_obj = Scene.Find("thread#" .. id)
    if thread_obj ~= nil then
        thread_obj:setAlwaysActive(false)
        thread_obj:setHidden(true)
        thread_obj:destroy()
        return true
    else
        return false
    end
end

---Wait until a thread's function has returned
---@param id integer
function Thread.Wait(id)
    local thread_obj = Scene.Find("thread#" .. id)
    if thread_obj == nil then return end
    while not thread_obj.complete do
        Program.Wait(0.01)
    end
end

---Get the return values of the given thread's function in a table
---@param id integer
---@return any
function Thread.GetReturn(id)
    ---@class SceneObject
    ---@field ret any
    local thread_obj = Scene.Find("thread#" .. id)
    if thread_obj == nil then
        return
    end
    return thread_obj.ret
end

---Test if a thread exists with the given id
---@param id integer
---@return boolean
function Thread.Exists(id)
    return Scene.Find("thread#" .. id) ~= nil
end

Async = Thread.New
