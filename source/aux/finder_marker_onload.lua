local self = ...
self:setHidden(true)
while self.parent == nil do
    Program.Wait(0.02)
end
while true do
    self:setPosition(self.parent:position() + Vector3.New(0, 20, 70))
    Program.Wait(0.05)
    local pos = self:position()
    if (not M.finder_show_markers) or M.finder_clean_mode or self.dead then
        self:setHidden(true)
    elseif not Camera.IsPointVisible(pos) then
        self:setHidden(true)
    else
        local left = EdgeTest.Ruler(pos, Vector3.New(-1), 5)
        local right = EdgeTest.Ruler(pos, Vector3.New(1), 5)
        local top = EdgeTest.Ruler(pos, Vector3.New(0, 1), 5)
        local bottom = EdgeTest.Ruler(pos, Vector3.New(0, -1), 5)
        local width = left + right
        local height = top + bottom
        local x = left / width
        local y = top / height
        self:setHidden(not Util.Inrange(Vector3.New(x, y), Vector3.New(0.5, 0.5), 0.25))
    end
end
