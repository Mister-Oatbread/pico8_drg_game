

function loot_bug(x,y)
    return pacifist(x,y,"loot_bug")
end

function cave_angel(x,y)
    return pacifist(x,y,"cave_angel")
end

function egg(x,y)
    return pacifist(x,y,"egg")
end

function pacifist(x,y,type)
    local frame=1
    local damaged_since=60
    local health=type=="cave_angel" and 20 or 30
    local alive=true
    local creature_damage=0
    local hitbox={x={2,7},y={1,7}}

    local step_frequency = type=="egg" and 5 or 30
    local extra_movement = type=="egg" and -1 or 1
    
    local cave_angel_x_flip=coinflip()

    local function update()
        if playing then
            y+=1
            if frame%step_frequency==0 then y+=extra_movement end
        end
        frame=frame%(2*step_frequency)+1
        damaged_since=min(damaged_since+1,1000)
    end

    local function damage(damage_received,player)
        damaged_since=0
        if type=="egg" then
            sfx(32,3)
        else
            sfx(33,3)
        end

        health-=damage_received
        if health<=0 then
            alive=false
            if type=="egg" then
                player.give_resources(.5)
                player.give_health(1)
                player.give_points(50)
                no_eggs_killed = false
            elseif type=="loot_bug" then
                player.give_resources(.2)
                killed_loot_bugs.add(loot_bug_names[sample_one(1,#loot_bug_names)])
            else
                no_cave_angels_killed=false
            end
        end
    end

    local function draw()
        local sprite=30
        if damaged_since<15 then
            pal(15,2)
            pal(12,2)
        end
        if type=="cave_angel" then
            local sprite=14
            if frame>step_frequency then sprite+=1 end
            spr(sprite,x,y,1,1,cave_angel_x_flip,false)
        else
            local sprite = type=="egg" and 51 or 30
            spr(sprite,x,y,1,1,frame>step_frequency,false)
        end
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


