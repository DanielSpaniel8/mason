---A debugging library for Swordigo with real-time logging to a file.
---Provides functions for logging messages, warnings, and errors, with
---automatic timestamping and optional in-game notifications.
---@module 'Debug'

---Debug library table.
---@class Debug
---@field Logs table containing all log entries in memory.
---@field LogFile string current log file path.
Debug = {
    Logs = {},
    LogFile = "/ExternalFiles/latestlog.txt"
}

local function timestamp()
    return os.date("%Y-%m-%d %H:%M:%S")
end

local function appendLog(entry)
    table.insert(Debug.Logs, entry)

    local f = io.open(Debug.LogFile, "a")
    if f then
        f:write(entry .. "\n")
        f:close()
    end
end

local function formatLog(level, file, title, desc)
    return string.format("[%s] [%s] [%s] %s - %s", timestamp(), level, file, title, desc)
end

---Initializes the debug system.
---Creates (or clears) the log file at `Debug.LogFile`.
function Debug.Init()
    local f = io.open(Debug.LogFile, "w")
    if f then
        f:write("Game Started - " .. timestamp())
        f:close()
    end
end

---Sets the output log file path.
---Creates (or clears) the new file.
---@param path string Path to the new log file.
function Debug.SetFile(path)
    Debug.LogFile = path
    local f = io.open(Debug.LogFile, "w")
    if f then f:close() end
end

---Logs a standard message.
---@param file string The source file or module name.
---@param title string A short title for the log entry.
---@param desc string A detailed description.
function Debug.Log(file, title, desc)
    appendLog(formatLog("LOG", file, title, desc))
end

---Logs a warning message.
---@param file string The source file or module name.
---@param title string A short title for the warning.
---@param desc string A detailed description.
function Debug.Warn(file, title, desc)
    appendLog(formatLog("WARN", file, title, desc))
end

---Logs an error message.
---Triggers an in-game notification (if `LNI` is available)
---and raises a Lua error after logging.
---@param file string The source file or module name.
---@param title string A short title for the error.
---@param desc string A detailed description.
---@raise Always raises a Lua error after logging.
function Debug.Error(file, title, desc)
    appendLog(formatLog("ERROR", file, title, desc))

    if LNI then
        Game.ShowNotification("An error occurred. Please check logs.")
    end

    error(title or "Unknown error")
end

---Initialize log file on load
Debug.Init()
