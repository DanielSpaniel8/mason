---@class SceneObject
local self = ...

if self.parent == nil then
    if M.Debug then
        Game.ShowNotification("no parent: " .. self:identifier())
    end
else
    M.finder_target = self.parent:identifier()
end
