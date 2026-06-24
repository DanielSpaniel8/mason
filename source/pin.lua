Pin = {}

function Pin.Setup()
    local pins = db.pins
    if #pins < 24 then
        for _ = #pins + 1, 24 do
            pins[#pins + 1] = "-"
        end
    end
    db.pins = pins
end

function Pin.Add(type)
    local temp_pins = {}
    for k, v in db.pins:pairs() do
        temp_pins[k] = v
    end
    local pos = #temp_pins + 1
    db.pins[pos] = type
end

function Pin.Menu()
    local complete = false
    local action = "select"
    local pins = {}

    local function use_pin(pin)
        complete = true
        if pin ~= "-" then
            M.Add(pin, nil, nil, Pin.Menu)
        else
            Pin.Menu()
        end
    end

    local function cycle_action()
        if action == "select" then
            action = "change"
        else
            action = "select"
        end
    end

    local function back()
        complete = true
        M.Main()
    end
    local function exit()
        complete = true
        Mini.SetControlsHidden(false)
        Camera.ResetFocus()
        M.busy = false
    end

    local buttons = {
        { "New pin:", { 0.05, 0.30 } },
        { "Object", { 0.05, 0.40 }, M.Select, "objects", 1, 1, true, hold_for_child = true },
        { "Entity", { 0.05, 0.50 }, M.Select, "entities", 1, 1, true, hold_for_child = true },
        { "GroundMesh", { 0.05, 0.60 }, M.Select, "groundmeshes", 1, 1, true, hold_for_child = true },
        { "Action: " .. action, { 0.05, 0.10 }, cycle_action },
        { "Back", { 0.02, 0.77 }, back },
        { "X", { 0.02, 0.90 }, exit },
    }

    while not complete do
        pins = {}
        for k, v in db.pins:pairs() do
            pins[k] = v
        end
        local page = Util.Paginate(
            pins,
            use_pin,
            { rows = 8, columns = 3 },
            { width = 0.75, height = 0.95 },
            { x = 0.25, y = 0.05 },
            1
        )

        buttons = Util.JoinTable(buttons, page)
        Button.Menu(buttons)
    end
end
