local gfx = playdate.graphics

class("Menu").extends(gfx.sprite)

function Menu:init() 
    Menu.super.init(self)
    local imageMenu = gfx.image.new("images/menu")
    self:setImage(imageMenu)
    self:moveTo(200, 120)
    self:add()
end