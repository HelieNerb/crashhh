local gfx = playdate.graphics 

local types = {
    sol = function(o) Sol(o.x, o.y, o.largeur) end,
    victime = function(o) 
        Victime(o.x, o.y) 
        totalVictimes = totalVictimes + 1
    end,
    rampe = function(o) Rampe(o.x, o.y) end,
    stop = function(o) Stop(o.x, o.y) end,
    drapeau = function(o) Drapeau(o.x, o.y) end,
}

function chargerNiveau(chemin, player)
    local niveau = json.decodeFile(chemin)
    assert(niveau, "niveau illisible : " .. chemin)

    player:moveTo(niveau.depart.x, niveau.depart.y)

    for _, o in ipairs(niveau.objets) do
        assert(types[o.type], "type inconnu : " .. tostring(o.type))
        types[o.type](o)
    end 
end 