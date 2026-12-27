import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"

import "victime"
import "obstacles"
import "player"
import "camera"
import "menuPrincipal"
import "chargerNiveau"

local gfx = playdate.graphics

local playerSprite = nil
local level = nil

score = 0
dt = 0

local etat = "titre"
local menu = Menu()

function playdate.update()

    if etat == "titre" then
        gfx.sprite.update()
        if playdate.buttonJustPressed(playdate.kButtonA) then 
            menu:remove()
            gfx.sprite.update()
            etat = "jeu"
            gameSetup()
        end 
    end

    if etat == "jeu" then 
        dt = playdate.getElapsedTime()
        playdate.resetElapsedTime()

        Camera.suivre(playerSprite)
        
        gfx.sprite.redrawBackground()
        gfx.sprite.update()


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
    playdate.timer.updateTimers()
end

function gameSetup()

    playerSprite = Player(0, 0)
    Camera.initFond()
    chargerNiveau("levels/niveau1.json", playerSprite)

end 

function gameEnd()
    etat = "fin"
    gfx.sprite.removeAll()
    gfx.sprite.update()

    playdate.timer.performAfterDelay(3000, function() 
        playdate:restart()
    end)
    
end 

--debug
function playdate.keyPressed(key)
    if key == "p" and etat == "jeu" then
        print( "X : " .. tostring(playerSprite.x) .. ", Y : " .. tostring(playerSprite.y) ) 
    end 
end 