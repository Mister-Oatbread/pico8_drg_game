

function grunt(x,y)
    return generic_bug(x,y,"grunt")
end

function slasher(x,y)
    return generic_bug(x,y,"slasher")
end

function praetorian(x,y)
    return generic_bug(x,y,"praetorian")
end

function oppressor(x,y)
    return generic_bug(x,y,"oppressor")
end

function generic_bug(x,y,type)
    local frame=1
    local damaged_since=60
    local alive=true
    local creature_damage=type=="slasher" and 2 or 1
    local size=(type=="slasher" or type=="grunt") and 1 or 2
    local hitbox=size==1 and {x={1,8},y={1,8}}
                or type=="praetorian" and {x={4,13},y={2,14}}
                or type=="oppressor" and {x={2,15},y={1,14}}
    local health = type=="grunt" and 40
                or type=="slasher" and 50
                or type=="praetorian" and 100
                or type=="oppressor" and 120
    local step_frequency = type=="grunt" and 6
                        or type=="slasher" and 4
                        or type=="praetorian" and 20
                        or type=="oppressor" and 30
    local sprite = type=="grunt" and 1
                or type=="slasher" and 2
                or type=="praetorian" and 3
                or type=="oppressor" and 5
    local kill_reward = type=="grunt" and 1
                       or type=="slasher" and 2
                       or type=="praetorian" and 3
                       or type=="oppressor" and 5
    local spitting=false

    local function update()
        if playing then y+=1 end
        if playing and not spitting then
            if frame%step_frequency==0 then
                y+=1
            end
            frame=frame%(2*step_frequency)+1
        end

        for player in all(players) do
            if not spitting and type=="praetorian" and abs(x-player.x()-4)<20 and player.y()-y<20 then
                spit_spit("praet_spit",x,y+16)
                spitting=true
            end
        end
        damaged_since+=1
        damaged_since=min(damaged_since+1,1000)
    end

    local function damage(damage_received,player)
        if type=="oppressor" then
            damage_received=0
            sfx(47,3)
        else
            sfx(33,3)
        end
        damaged_since=0
        health-=damage_received
        if health<=0 then
            alive=false
            if size==2 then
                spit_spit("praet_cloud",x,y)
            end
            player.give_points(kill_reward)
        end
    end

    local function draw()
        if damaged_since<15 then
            if type=="praetorian" then
                pal(3,2)
            elseif type=="grunt" or type=="slasher" then
                pal(4,2)
            end
        end
        spr(sprite,x,y,size,size,frame>step_frequency,false)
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


