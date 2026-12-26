local gfx = playdate.graphics

class("Rampe").extends(gfx.sprite)

function Rampe:init(x, y)
    Rampe.super.init(self)

    local imageRampe = gfx.image.new("images/rampe")
    self:setImage(imageRampe)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self.traversable = true
    self.isRampe = true
    self:add()

end

class("Stop").extends(gfx.sprite)

function Stop:init(x,y)
    Stop.super.init(self)

    local imageStop = gfx.image.new("images/stop")
    self:setImage(imageStop)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self.traversable = true
    self.isStop = true
    self:add()
end 