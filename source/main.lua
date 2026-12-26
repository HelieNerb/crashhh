import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

local gfx = playdate.graphics

local playerSprite = nil
local playerSpeed = 0
local ySpeed = 0
local cameraX, cameraY = 0, 0
local dt = 0
local playerAngle = 0
local playerIsDead = false

local score = 0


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
    self:setCollideRect(0, 0, self:getSize())
    self.isVictime = false
    local scoreIncrease = 1

    score = score + scoreIncrease 


    playdate.timer.performAfterDelay(3000, function() 
        self:remove()
    end)
end 

function Victime:update()


    self.vitesseY = math.min(15, self.vitesseY + 10 * dt)
    self.vitesseX = math.max(0, self.vitesseX - 5 * dt)


    local _, _, collisions, nombre = self:moveWithCollisions(self.x + self.vitesseX, self.y + self.vitesseY)
    for i = 1, nombre do
        if collisions[i].normal.y == -1 then   -- posée sur le sol
            self.vitesseY = 0
        end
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

function gameSetup()



    local playerImage = gfx.image.new("images/car")
    assert( playerImage )

    playerSprite = gfx.sprite.new(playerImage)
    playerSprite:moveTo(10, 120)
    playerSprite:setCollideRect(0, 0, playerSprite:getSize())
    playerSprite:add()

    local sol = gfx.sprite.new(gfx.image.new(10000, 16, gfx.kColorBlack))
    sol:setCenter(0, 0)
    sol:moveTo(0, 224)
    sol:setCollideRect(0, 0, sol:getSize())
    sol:add()


    local nuages = gfx.image.new("images/nuage")
    assert(nuages)
    local largeur, hauteur = nuages.width * 5, nuages.height * 10

    gfx.sprite.setBackgroundDrawingCallback( function() 
        gfx.setColor(gfx.kColorWhite)
        gfx.fillRect(math.floor(cameraX), math.floor(cameraY), 400, 240)
        gfx.setColor(gfx.kColorBlack)

        local departX = math.floor(-cameraX * 0.3) % largeur - largeur
        local departY = math.floor(-cameraY * 0.3) % hauteur - hauteur

        for x = departX, 400, largeur do
            for y = departY, 240, hauteur do
                nuages:drawIgnoringOffset(x, y)
            end 
        end 
    end)



    local sol2 = gfx.sprite.new(gfx.image.new(10000, 16, gfx.kColorBlack))
    sol2:setCenter(0, 0)
    sol2:moveTo(400, 110)
    sol2:setCollideRect(0, 0, sol:getSize())
    sol2:add()

    Rampe(350, 120)
    Stop(350, 200)

end 

gameSetup()

function playdate.update()
    dt = playdate.getElapsedTime()
    playdate.resetElapsedTime()

    local vitesseMax = 30
    local vitesseReculMax = 10
    local acceleration = 30
    local maxFallSpeed = 15
    local gravite = 30


    if playerSpeed > 0 then
        playerSpeed = math.max(0, playerSpeed - 20*dt)
    elseif playerSpeed < 0 then
        playerSpeed = math.min(0, playerSpeed + 20*dt)
    end

    if playdate.buttonIsPressed(playdate.kButtonRight) and not playerIsDead then 
        playerSpeed = math.min(vitesseMax, playerSpeed + acceleration * dt)
    end 

    if playdate.buttonIsPressed(playdate.kButtonLeft) and not playerIsDead then 
        playerSpeed = math.max(-vitesseReculMax, playerSpeed - acceleration * dt)
    end 

    if playdate.buttonJustPressed(playdate.kButtonA) and not playerIsDead and ySpeed == 0 then 
        ySpeed = -12
    end 

    ySpeed = math.min(maxFallSpeed, ySpeed + gravite * dt)

    local _, _, collisions, nombre = playerSprite:moveWithCollisions(playerSprite.x + playerSpeed, playerSprite.y + ySpeed)

    local surRampe = false
    for i = 1, nombre do 
        c = collisions[i]
        if c.other.isRampe then 
            surRampe = true
        elseif c.normal.y ~= 0 then
            ySpeed = 0
        end
    end

    --saut rampe
    if surRampe then 
        playerSpeed = 30
        ySpeed = -20
    end 


    --camera
    local cibleX = playerSprite.x - 100
    local cibleY = playerSprite.y - 150
    cameraX = cameraX + (cibleX - cameraX) * math.min(1, 5 * dt)
    cameraY = cameraY + (cibleY - cameraY) * math.min(1, 12 * dt)

    gfx.setDrawOffset(-math.floor(cameraX), -math.floor(cameraY))
    
    gfx.sprite.redrawBackground()
    gfx.sprite.update()
    playdate.timer.updateTimers()

    --textes
    local texteVitesse = string.format("Vitesse : %.1f", math.abs(playerSpeed))
    local x, y = math.floor(cameraX) + 5, math.floor(cameraY) + 5
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(x - 2, y - 2, 110, 22)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawText(texteVitesse, x, y)

    local texteScore = string.format("Score : %.0f", score)
    x, y = math.floor(cameraX) + 5, math.floor(cameraY) + 30
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(x - 2, y - 2, 110, 22)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawText(texteScore, x, y)

    --fait tourner le joueur si mort
    if playerIsDead then
        playerAngle = (playerAngle + 360*dt) % 360
        playerSprite:setRotation(playerAngle)
        local deadText = "Vous etes MORT."
        gfx.setColor(gfx.kColorBlack)
        gfx.drawText(deadText, math.floor(cameraX) + 140, math.floor(cameraY) + 120)
    end 
end

function playerSprite:collisionResponse(other)
    if other.isVictime then 
        other:projeter(playerSpeed >= 0 and 1 or -1, playerSpeed)
    end 

    if other.isStop then
        playerIsDead = true 
        playerSpeed = -30
        ySpeed = -10
    end 

    if other.traversable then
        return gfx.sprite.kCollisionTypeOverlap
    end
    return gfx.sprite.kCollisionTypeSlide
end

function Victime:collisionResponse(other)
    if other == playerSprite then
        return gfx.sprite.kCollisionTypeOverlap
    end 
    
    return gfx.sprite.kCollisionTypeSlide
end