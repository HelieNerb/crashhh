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
    local sizeX, sizeY = self:getSize()
    self:setCollideRect(10, 10, sizeX - 10, sizeY - 10)
    self.traversable = true
    self.isStop = true
    self:add()
end 

class("Sol").extends(gfx.sprite)

function Sol:init(x, y, l)
    Sol.super.init(self)

    local solImg = gfx.image.new(l, 10, gfx.kColorBlack)
    self:setImage(solImg)
    self:setCenter(0, 0)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self:add()
end 

class("Drapeau").extends(gfx.sprite)

function Drapeau:init(x, y)
    Drapeau.super.init(self)

    local drapeauImg = gfx.image.new("images/drapeau")
    self:setImage(drapeauImg)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self.traversable = true
    self.isFlag = true
    self:add()
end