local gfx = playdate.graphics

class("Player").extends(gfx.sprite)

function Player:init(x, y)
    self.angle = 0
    self.isDead = false
    self.xSpeed = 0
    self.ySpeed = 0
    self.isPlayer = true
    self.reachedEnd = false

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

    if not self.isDead then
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
    end 

    self.ySpeed = math.min(maxFallSpeed, self.ySpeed + gravite * dt)

    if not self.isDead then
        local _, _, collisions, nombre = self:moveWithCollisions(self.x + self.xSpeed, self.y + self.ySpeed)

        local surRampe = false
        local surStop = false
        local surDrapeau = false
        for i = 1, nombre do 
            c = collisions[i]
            if c.other.isRampe then 
                surRampe = true
            elseif c.other.isStop then
                surStop = true
            elseif c.other.isFlag then
                surDrapeau = true 
            elseif c.normal.y ~= 0 then
                self.ySpeed = 0
            end
        end
        --saut rampe
        if surRampe then 
            self.xSpeed = 30
            self.ySpeed = -20
        end 
        --sur stop
        if surStop then
            self.xSpeed = -15
            self.ySpeed = -15
            self.isDead = true 
            self:clearCollideRect()
        end 
        --sur drapeau
        if surDrapeau then 
            self.reachedEnd = true
        end 



    elseif self.isDead then 
        self:moveTo(self.x + self.xSpeed, self.y + self.ySpeed)

        --tourner si mort
        self.angle = (self.angle + 360*dt) % 360
        self:setRotation(self.angle)
    end 


    if self.y > 500 then
        self.isDead = true
    end 
end 

function Player:collisionResponse(other)
    if other.isVictime then 
        other:projeter(self.xSpeed >= 0 and 1 or -1, math.abs(self.xSpeed))
    end 

    if other.traversable then
        return gfx.sprite.kCollisionTypeOverlap
    end
    return gfx.sprite.kCollisionTypeSlide
end