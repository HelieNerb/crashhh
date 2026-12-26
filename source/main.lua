import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

import "victime"
import "obstacles"
import "player"
import "camera"
import "menuPrincipal"

local gfx = playdate.graphics

local playerSprite = nil

score = 0
dt = 0

local etat = "titre"

function gameSetup()

    Camera.initFond()

    local sol = gfx.sprite.new(gfx.image.new(10000, 16, gfx.kColorBlack))
    sol:setCenter(0, 0)
    sol:moveTo(0, 224)
    sol:setCollideRect(0, 0, sol:getSize())
    sol:add()

    playerSprite = Player(10, 120)
    Victime(200, 120)

end 

gameSetup()


function playdate.update()
    dt = playdate.getElapsedTime()
    playdate.resetElapsedTime()

    Camera.suivre(playerSprite)
    
    gfx.sprite.redrawBackground()
    gfx.sprite.update()
    playdate.timer.updateTimers()

    --textes
    local texteVitesse = string.format("Vitesse : %.1f", math.abs(playerSprite.xSpeed))
    local x, y = math.floor(Camera.x) + 5, math.floor(Camera.y) + 5
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(x - 2, y - 2, 110, 22)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawText(texteVitesse, x, y)

    local texteScore = string.format("Score : %.0f", score)
    x, y = math.floor(Camera.x) + 5, math.floor(Camera.y) + 30
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(x - 2, y - 2, 110, 22)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawText(texteScore, x, y)

end