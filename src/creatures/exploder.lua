

function exploder(x, y)
    local frame=1
    local damaged_since=60
    local health=10
    local alive=true
    local creature_damage=1
    local hitbox={x={1,8},y={1,8}}
    local is_exploding=false

    local function update()
        if playing and not is_exploding then
            y+=1
            if frame%6==0 then y+=1 end
        end
        damaged_since+=1
        frame=frame%12+1
    end

    local function damage(damage_received,player)
        sfx(33,3)
        damaged_since=0
        health-=damage_received
        if health<=0 then
            alive=false
            player.give_points(10)
        end
    end

    local function explode()
        is_exploding=true
        spit_explosion(x+3,y+3)
    end

    local function draw()
        if damaged_since<15 then pal(4,2) end
        local x_flip=frame>6
        spr(12,x,y,1,1,x_flip,false)
        pal()
    end

    return {
        update=update,
        damage=damage,
        creature_damage=creature_damage,
        draw=draw,
        hitbox=hitbox,
        x=function() return x end,
        y=function() return y end,
        is_alive=function() return alive end,
    }
end


