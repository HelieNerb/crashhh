local gfx = playdate.graphics

class("Player").extends(gfx.sprite)

function Player:init(x, y)
    self.angle = 0
    self.isDead = false
    self.xSpeed = 0
    self.ySpeed = 0
    self.isPlayer = true

    Player.super.init(self)

    local playerImage = gfx.image.new("images/car")
    assert( playerImage )

    self:setImage(playerImage)
    self:moveTo(x, y)
    self:setCollideRect(0, 0, self:getSize())
    self:add()
end 
    
function Player:update() 
    local vitesseMax = 30
    local vitesseReculMax = 10
    local acceleration = 30
    local maxFallSpeed = 15
    local gravite = 30

    if self.xSpeed > 0 then
        self.xSpeed = math.max(0, self.xSpeed - 20*dt)
    elseif self.xSpeed < 0 then
        self.xSpeed = math.min(0, self.xSpeed + 20*dt)
    end

    if playdate.buttonIsPressed(playdate.kButtonRight) and not self.isDead then 
        self.xSpeed = math.min(vitesseMax, self.xSpeed + acceleration * dt)
    end 

    if playdate.buttonIsPressed(playdate.kButtonLeft) and not self.isDead then 
        self.xSpeed = math.max(-vitesseReculMax, self.xSpeed - acceleration * dt)
    end 

    if playdate.buttonJustPressed(playdate.kButtonA) and not self.isDead and self.ySpeed == 0 then 
        self.ySpeed = -12
    end 

    self.ySpeed = math.min(maxFallSpeed, self.ySpeed + gravite * dt)

    local _, _, collisions, nombre = self:moveWithCollisions(self.x + self.xSpeed, self.y + self.ySpeed)

    local surRampe = false
    for i = 1, nombre do 
        c = collisions[i]
        if c.other.isRampe then 
            surRampe = true
        elseif c.normal.y ~= 0 then
            self.ySpeed = 0
        end
    end
    --saut rampe
    if surRampe then 
        self.xSpeed = 30
        self.ySpeed = -20
    end 

    --fait tourner le joueur si mort
    if self.isDead then
        self.angle = (self.angle + 360*dt) % 360
        self:setRotation(self.angle)
    end 
end 

function Player:collisionResponse(other)
    if other.isVictime then 
        other:projeter(self.xSpeed >= 0 and 1 or -1, self.xSpeed)
    end 

    if other.isStop then
        self.isDead = true 
        self.xSpeed = -30
        self.ySpeed = -10
    end 

    if other.traversable then
        return gfx.sprite.kCollisionTypeOverlap
    end
    return gfx.sprite.kCollisionTypeSlide
end