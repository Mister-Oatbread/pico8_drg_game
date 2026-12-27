

-- sends a bullet out from the current location of the player
function fire_bullet(number)
    local player=players[number]
    local player_role=player.get_role()

    bullets.add({
        x=player.x()+2,
        y=(player.y())-8,
        owner=player,
        speed=player_role=="engineer" and 1 or 6,
        damage=player_role=="gunner" and 6 or player_role=="engineer" and 10 or 10,
        piercing=player_role=="engineer",
        sprite=player_role=="engineer" and 27 or 29,
        -- PIERCING IS CURRENTLY NOT SUPPORTED
        -- piercing=player.get_role()=="gunner",
    })
end

-- fires a general spit from a creature, which gets constructed differently
-- depending on the type argument
function new_spit(spit_type,x,y)
    local sprite,speed,size,hitbox,persists,damage,is_active
    local x_flip,y_flip=false,false
    local frame=0
    local return_table

    if spit_type=="praet_spit" then
        sprite=9
        speed=1
        size=2
        hitbox={x={4,12},y={1,16}}
        persists=true
        damage=1
        is_active=false
    elseif spit_type=="praet_cloud" then
        sprite=7
        speed=1
        size=2
        hitbox={x={1,16},y={1,16}}
        persists=true
        damage=1
        is_active=false
    elseif spit_type=="mactera_spit" then
        sprite=28
        speed=2
        size=1
        hitbox={x={5,5},y={6,8}}
        persists=false
        damage=1
        is_active=true
    end

    local function update()
        -- compensate forward velocity when game is not gaming
        if at_title_screen then
            y-=1
        end
        y+=speed

        if type=="praet_spit" then
            x_flip=frame>30
        elseif type=="praet_cloud" then
            x_flip=frame>30
            y_flip=abs(frame-30)<15
        end
        frame=(frame+1)%60

        return_table.x = x
        return_table.y = y
        return_table.is_active = is_active
    end

    local function draw()
        spr(sprite,x,y,size,size,x_flip,y_flip)
    end

    return_table = {
        update=update,
        draw=draw,
        x=x,
        y=y,
        persists=persists,
        damage=damage,
        hitbox=hitbox,
        is_active=is_active,
    }
    return return_table
end

function new_menace_spit(x,y,x_vel,y_vel)
    local return_table

    local function update()
        x+=x_vel
        y+=y_vel

        return_table.x = x
        return_table.y = y
    end

    return_table = {
        update=update,
        draw=function() pset(flr(x),flr(y),12) end,
        x=x,
        y=y,
        persists=false,
        damage=1,
        hitbox={x={1,1},y={1,1}},
        is_active=true,
    }
    return return_table
end

function new_explosion(x,y)
    local frame=0
    local explosion_colors={7,10,9}
    local stage, radius
    local return_table

    local function get_hitbox()
        local half_edge = flr(.8*radius)
        return {x={-half_edge, half_edge}, y={-half_edge, half_edge}}
    end

    local function update()
        stage = frame<10 and 1 or
                frame<20 and 2 or
                frame<30 and 3 or
                4
        y+=1
        radius = ceil(frames/4)
        if stage==4 then return_table.is_active=false end

        return_table.x=x
        return_table.y=y
        return_table.hitbox=get_hitbox()
    end

    return_table = {
        update=update,
        draw=function() circ(x,y,radius,explosion_colors[stage]) end,
        x=x,
        y=y,
        persists=true,
        damage=1,
        hitbox=get_hitbox(),
        is_active=true
    }
    return return_table
end

function spit_explosion(x,y)
    spits.add(new_explosion(x, y))
end

function spit_menace_spit(x,y,x_vel,y_vel)
    spits.add(new_menace_spit(x,y,x_vel,y_vel))
end

-- adds a spit to the spits list
function spit_spit(spit_type,x,y)
    spits.add(new_spit(spit_type,x,y))
end

function update_projectiles()
    local spit,bullet
    for i=bullets.size(),1,-1 do
        bullet=bullets.get(i)
        bullet.y-=bullet.speed
        if bullet.y<=91 then
            bullets.deletei(i)
        end
    end
    for i=spits.size(),1,-1 do
        spit=spits.get(i)
        spit.update()
        if outside_of_screen(spit.x, spit.y) then
            spits.deletei(i)
        end
    end
end

function draw_projectiles()
    for i=1,bullets.size() do
        local bullet=bullets.get(i)
        spr(bullet.sprite, bullet.x, bullet.y)
    end
    for i=1,spits.size() do
        spits.get(i).draw()
    end
end

-- takes in bullet and returns hitbox ready to be processed by are_colliding()
function get_bullet_hitbox(bullet)
    if bullet.sprite==27 then
        return {
            x={bullet.x+2,bullet.x+8},
            y={bullet.y+5,bullet.y+5},
        }
    else
        return {
            x={bullet.x+4,bullet.x+4},
            y={bullet.y+5,bullet.y+15},
        }
    end
end

-- takes spit and returns the corresponding hitbox
function get_spit_hitbox(spit)
    local x1=spit.hitbox.x[1]+spit.x-1
    local x2=spit.hitbox.x[2]+spit.x-1
    local y1=spit.hitbox.y[1]+spit.y-1
    local y2=spit.hitbox.y[2]+spit.y-1
    return {x={x1,x2}, y={y1,y2}}
end


