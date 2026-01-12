-- EdgeTest library
--
-- EdgeTest contains many utilities for finding points relative to the screen
-- and converting between world positions and screen positions
-- a world position is a position in the scene, e.g.  (80, 120, 0).  (0,0,0) is the center of the world
-- a screen position is a point in the screen
-- measured from the top left corner e.g.  (0.15, 0.77)
-- (0.5, 0.5) is the center of the screen and (0, 0) is the top left corner
EdgeTest = EdgeTest or {}

EdgeTest.Debug = false

EdgeTest.Steps = {
    left = Vector3.New(-1, 0), -- -x (left)
    up = Vector3.New(0, 1),    -- +y (up)
    right = Vector3.New(1, 0), -- +x (right)
    down = Vector3.New(0, -1), -- -y (down)
}

local function vector_match(a, b)
    return (
        a:x() == b:x()
        and a:y() == b:y()
        and a:z() == b:z()
    )
end

---find a point that is on-screen, return zero if it couldn't be found
---@return Vector3 focus
function EdgeTest.FindVisible()
    for i = -7600, 23000, 750 do
        for j = -5000, 15000, 750 do
            if Camera.IsPointVisible(Vector3.New(i, j, -5000)) then
                return Vector3.New(i, j, -5000)
            end
        end
    end
    if EdgeTest.Debug then
        Game.ShowNotification("ET.FindVisible: defaulting")
        Program.Wait(1.5)
    end
    return Vector3.New(0)
end

---find the point at the center of the screen
---@param depth number
---@param visible? Vector3
---@return Vector3
function EdgeTest.FindFocus(depth, visible)
    if not visible then visible = EdgeTest.FindVisible() end
    local corner, width, height = EdgeTest.Test(depth)
    local center = corner + Vector3.New(width / 2, -(height / 2), depth)
    return center
end

---move point to the screen center and return it
---@param point? Vector3
---@return Vector3
function EdgeTest.Center(point)
    if point == nil then point = EdgeTest.FindVisible() end
    if not Camera.IsPointVisible(point) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Center: point invisible")
            Program.Wait(1.5)
        end
        return Vector3.New(0)
    end
    local dimensions = {}
    for key, vector in pairs(EdgeTest.Steps) do
        dimensions[key] = EdgeTest.Ruler(point, vector)
    end
    local corner = point + Vector3.New(-dimensions["left"], dimensions["up"])
    local width, height = (dimensions["left"] + dimensions["right"]), (dimensions["up"] + dimensions["down"])
    return corner + Vector3.New(width / 2, -(height / 2))
end

---move point towards or away from the camera,
---keeping it in screen center, until it reaches depth
---@param point Vector3
---@param depth? number
---@return Vector3
function EdgeTest.Dolly(point, depth)
    if not Camera.IsPointVisible(point) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Dolly: point invisible")
            Program.Wait(1.5)
        end
        return Vector3.New(0)
    end
    if not depth then depth = 0 end
    local movement = 50
    if point:z() > depth then movement = -movement end
    if Math.Abs(point:z() - depth) < Math.Abs(movement) then
        return Vector3.New(point:x(), point:y(), depth)
    end
    point = EdgeTest.Center(point)

    local dolly_distance = depth - point:z()

    local left = EdgeTest.Ruler(point, Vector3.New(-1))
    local right = EdgeTest.Ruler(point, Vector3.New(1))
    local top = EdgeTest.Ruler(point, Vector3.New(0, 1))

    -- when the point moves toward the camera, the distance to the screen edges
    -- decreases due to perspective, this corrects that
    local test_point = point + Vector3.New(0, 0, movement)
    local point_width = left + right
    local test_width = (EdgeTest.Ruler(test_point, Vector3.New(-1))
        + EdgeTest.Ruler(test_point, Vector3.New(1)))
    local scale_change = point_width / test_width

    -- test how much point moves on-screen when dollied
    local test_right = EdgeTest.Ruler(test_point, Vector3.New(1)) * scale_change
    local test_top = EdgeTest.Ruler(test_point, Vector3.New(0, 1)) * scale_change
    local horizontal_shift = test_right - right
    local vertical_shift = test_top - top

    -- work out what direction point needs to move in to stay on-screen
    local horizontal_angle = horizontal_shift / movement
    local vertical_angle = vertical_shift / movement

    return point + Vector3.New(
        dolly_distance * horizontal_angle,
        dolly_distance * vertical_angle,
        dolly_distance
    )
end

---test how many times step has to be added to start_pos before the edge of the screen is reached
---note that when start_center is further back, the distance will be greater due to perspective
---@param start_center Vector3 any world position on-screen and at the correct depth
---@param step Vector3 the direction to test e.g. for the left edge, (-1, 0, 0)
---@param precision? number
---@return number
function EdgeTest.Ruler(start_center, step, precision)
    precision = precision or 0.2
    if not Camera.IsPointVisible(start_center) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Ruler:point invisible")
            Program.Wait(1.5)
        end
        return 0
    end
    if step == Vector3.New(0, 0, 0) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Ruler:step is 0:0:0")
            Program.Wait(1.5)
        end
        return 0
    end

    local move = 0
    local inches = 0
    local center = start_center
    local function inch(inch_center, inch_step, step_size)
        local tick = 0
        local n = 0
        while Camera.IsPointVisible(inch_center) do
            if tick > 50000 then
                Program.Wait(0.00001)
                tick = 0
            end
            inch_center = inch_center + (inch_step * step_size)
            n = n + step_size
        end
        n = n - step_size
        inch_center = inch_center -
            (inch_step * step_size) -- move the tested position back on screen before testing more precisely
        return inch_center, n
    end
    local p = 1000
    while p > precision do
        center, move = inch(center, step, p)
        inches = inches + move
        p = p / 3
    end
    center, move = inch(center, step, precision)
    inches = inches + move
    return inches
end

---test the screen width and height
---returns a Vector3 which is the world position at the top-left corner of the screen
---and the width and height
---if center is not both passed and visible it defaults to EdgeTest.FindVisible
---@param depth? number any world position on-screen and at the correct depth
---@return Vector3 origin
---@return number width
---@return number height
function EdgeTest.Test(depth)
    if not depth then depth = 0 end
    local center = EdgeTest.Dolly(EdgeTest.FindVisible(), depth)
    if not Camera.IsPointVisible(center) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Test: dollied point invisible")
            Program.Wait(1.5)
        end
        return Vector3.New(0), 0, 0
    end
    local dimensions = {}
    for key, vector in pairs(EdgeTest.Steps) do
        dimensions[key] = EdgeTest.Ruler(center, vector)
    end
    local origin = center + Vector3.New(-dimensions["left"], dimensions["up"])
    local x = dimensions["left"] + dimensions["right"]
    local y = dimensions["up"] + dimensions["down"]
    if not Camera.IsPointVisible(origin) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Test: return point invisible")
            Program.Wait(1.5)
        end
    end
    return origin, x, y
end

---get the depth of the camera
---returns 60 less than the camera depth to make sure it will be outside the near clipping range
---@return number depth
function EdgeTest.Depth()
    local point = EdgeTest.Center()
    local depth = point:z()
    local test_amount = 500
    local start_width = (
        EdgeTest.Ruler(point, Vector3.New(-1))
        + EdgeTest.Ruler(point, Vector3.New(1))
    )
    local test = point + Vector3.New(0, 0, test_amount)
    local test_width = (
        EdgeTest.Ruler(test, Vector3.New(-1))
        + EdgeTest.Ruler(test, Vector3.New(1))
    )
    local difference = start_width - test_width
    local movement = (start_width / difference) * test_amount
    depth = depth + movement - 60 -- the near clipping range is 50, so put it safely outside
    return depth
end

---takes a screen position, written as portions of the screen width and height
---e.g. (0.5, 0.5) == the center of the screen
---returns a Vector3 for the corresponding world position
---@param x number the x axis of the screen position
---@param y number the y axis of the screen position
---@param depth number
---@return Vector3
function EdgeTest.World(x, y, depth)
    local corner, width, height = EdgeTest.Test(depth)
    if vector_match(corner, Vector3.New(0)) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.World:defaulting")
            Program.Wait(1.5)
        end
        return Vector3.New(0)
    end
    return corner + Vector3.New(width * x, -(height * y))
end

---get the screen position for a world position
---returns { 0, 0 } if the point is off-screen
---@param point Vector3
---@return table pos
function EdgeTest.Screen(point)
    if not Camera.IsPointVisible(point) then
        if EdgeTest.Debug then
            Game.ShowNotification("ET.Screen:point not visible")
            Program.Wait(1.5)
        end
        return { 0, 0 }
    end
    local l = EdgeTest.Ruler(point, Vector3.New(-1))
    local width = l + EdgeTest.Ruler(point, Vector3.New(1))
    local t = EdgeTest.Ruler(point, Vector3.New(0, 1))
    local height = t + EdgeTest.Ruler(point, Vector3.New(0, -1))
    return {
        l / width,
        t / height
    }
end
