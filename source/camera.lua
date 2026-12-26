local gfx = playdate.graphics

Camera = { x = 0, y = 0 }

function Camera.suivre(cible)
    Camera.x += (cible.x - 100 - Camera.x) * math.min(1, 5 * dt)
    Camera.y += (cible.y - 150 - Camera.y) * math.min(1, 12 * dt)
    gfx.setDrawOffset(-math.floor(Camera.x), -math.floor(Camera.y))
end

function Camera.initFond()
    local nuages = gfx.image.new("images/nuage")
        assert(nuages)
        local largeur, hauteur = nuages.width * 5, nuages.height * 10

        gfx.sprite.setBackgroundDrawingCallback( function() 
            gfx.setColor(gfx.kColorWhite)
            gfx.fillRect(math.floor(Camera.x), math.floor(Camera.y), 400, 240)
            gfx.setColor(gfx.kColorBlack)

            local departX = math.floor(-Camera.x * 0.3) % largeur - largeur
            local departY = math.floor(-Camera.y * 0.3) % hauteur - hauteur

            for x = departX, 400, largeur do
                for y = departY, 240, hauteur do
                    nuages:drawIgnoringOffset(x, y)
                end 
            end 
        end)
end 