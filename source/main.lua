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
totalVictimes = 0

local etat = "titre"
local menu = Menu()

local niveaux, choix = {}, 1
local minuterieFin = nil

local function listerNiveaux()
    niveaux = {}
    for _, fichier in ipairs(playdate.file.listFiles("levels")) do
        if fichier:match("%.json") then
            table.insert(niveaux, fichier)
        end 
    end 
    --tri par numero
    table.sort(niveaux, function(a,b)
        local na, nb = tonumber(a:match("%d+")) or 0, tonumber(b:match("%d+")) or 0
        if na ~= nb then return na < nb end
        return a < b 
    end)
    choix = 1
end 

local menuSysteme = playdate.getSystemMenu()

local function retourSelection()
    if minuterieFin then 
        minuterieFin:remove()
        minuterieFin = nil
    end 
    menuSysteme:removeAllMenuItems()
    gfx.sprite.removeAll()
    gfx.setDrawOffset(0, 0)
    etat = "selection"
end 

local function lancerNiveau(fichier)
    if minuterieFin then
        minuterieFin:remove()
        minuterieFin = nil
    end
    playdate.resetElapsedTime()   -- évite un dt énorme à la première image

    gfx.sprite.removeAll()
    Camera.initFond()
    Camera.x, Camera.y = 0, 0
    score = 0

    playerSprite = Player(0, 0)
    totalVictimes = 0
    chargerNiveau("levels/" ..fichier, playerSprite)
    etat = "jeu"

    menuSysteme:removeAllMenuItems()
    menuSysteme:addMenuItem("Recommencer", function()
        lancerNiveau(fichier)
    end)
    menuSysteme:addMenuItem("Niveaux", retourSelection)
end 

local function ecranResultat(titre)
    gfx.setDrawOffset(0, 0)
    gfx.clear()
    gfx.drawTextAligned("*" .. titre .. "*", 200, 60, kTextAlignment.center)
    gfx.drawTextAligned("Victimes : " .. score .. " / " .. totalVictimes, 200, 110, kTextAlignment.center)
    gfx.drawTextAligned("A: rejouer     B : niveaux", 200, 180, kTextAlignment.center)

    if playdate.buttonJustPressed(playdate.kButtonA) then
        lancerNiveau(niveaux[choix])
    elseif playdate.buttonJustPressed(playdate.kButtonB) then
        etat = "selection"
    end 
end 


function playdate.update()

    if etat == "titre" then
        if playdate.buttonJustPressed(playdate.kButtonA) then 
            menu:remove()
            etat = "selection"
            listerNiveaux()
        end 
        gfx.sprite.update()
    
    elseif etat == "jeu" then 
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

        if not minuterieFin then
            if playerSprite.isDead then 
                minuterieFin = playdate.timer.performAfterDelay(3000, function()
                    etat = "perdu"
                end)
            end 

            if playerSprite.reachedEnd then
                minuterieFin = playdate.timer.performAfterDelay(100, function()
                    etat = "fin"
                end)
            end 
        end

    elseif etat == "selection" then
        if playdate.buttonJustPressed(playdate.kButtonDown) then
            choix = choix % #niveaux + 1
        elseif playdate.buttonJustPressed(playdate.kButtonUp) then
            choix = (choix - 2) % #niveaux + 1
        end 

        gfx.setDrawOffset(0, 0)
        gfx.clear()
        gfx.drawText("*Choisis un niveau*", 20, 10)

        local premier = math.max(1, choix - 7) --la liste défile
        for i = premier, math.min(#niveaux, premier + 7) do
            local nom = niveaux[i]:gsub("%.json", "")
            local curseur = i == choix and "> " or "   "
            gfx.drawText(curseur .. nom, 20, 40 + (i - premier) * 22)
        end 

        if playdate.buttonJustPressed(playdate.kButtonA) then
            lancerNiveau(niveaux[choix])
        end 


    elseif etat == "fin" then
        ecranResultat("Niveau termine !")
    
    elseif etat == "perdu" then
        ecranResultat("Perdu !")
    end


    playdate.timer.updateTimers()
end


--debug
function playdate.keyPressed(key)
    if key == "p" and etat == "jeu" then
        print( "X : " .. tostring(playerSprite.x) .. ", Y : " .. tostring(playerSprite.y) ) 
    end 
end

