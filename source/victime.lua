local gfx = playdate.graphics

class("Victime").extends(gfx.sprite)

function Victime:init(x, y) 
    Victime.super.init(self)

    self.vitesseX, self.vitesseY = 0, 0
    self.angle = 0 

    local personnageImage = gfx.image.new("images/personnage")
    self:setImage(personnageImage)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self.traversable = true
    self.isVictime = true
    self:add()
end 

function Victime:hit()
    local deadImage = gfx.image.new("images/dead")
    self:setImage(deadImage)
    self:clearCollideRect()
    self.isVictime = false
    local scoreIncrease = 1

    score = score + scoreIncrease 

    playdate.timer.performAfterDelay(3000, function() 
        self:remove()
    end)
end 

function Victime:update()


    self.vitesseY = math.min(15, self.vitesseY + 10 * dt)
    if self.vitesseX > 0 then
        self.vitesseX = math.max(0, self.vitesseX - 5 * dt)
    elseif self.vitesseX < 0 then
        self.vitesseX = math.min(0, self.vitesseX + 5 * dt)
    end


    if self.isVictime then 
        local _, _, collisions, nombre = self:moveWithCollisions(self.x + self.vitesseX, self.y + self.vitesseY)
        for i = 1, nombre do
            if collisions[i].normal.y == -1 then   -- posée sur le sol
                self.vitesseY = 0
            end
        end
    elseif not self.isVictime then
        self:moveTo(self.x + self.vitesseX, self.y + self.vitesseY)
    end

    if not self.isVictime and self.vitesseY ~= 0 then
        self.angle = (self.angle + 360*dt) % 360
        self:setRotation(self.angle)
    end
end 

function Victime:projeter(direction, vitesse)
    self.vitesseX = vitesse * direction 
    self.vitesseY = -10
    self:hit()
end 

function Victime:collisionResponse(other)
    if other.isPlayer then
        return gfx.sprite.kCollisionTypeOverlap
    end 
    
    return gfx.sprite.kCollisionTypeSlide
end