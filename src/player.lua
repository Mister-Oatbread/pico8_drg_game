

-- this file contains the logic for the player character

-- initialize player
function new_player(number,role,x_suggestion,y_suggestion)
    local role_numbers={["driller"]=1,["gunner"]=2,["engineer"]=3}

    local max_ammo=role=="gunner" and 100 or 35
    local ammo=max_ammo
    local max_fuel=role=="driller" and 250 or 0
    local fuel=max_fuel
    local shot_delay=role=="gunner" and 1 or 3
    dset(10+number,role_numbers[role])

    local points=0
    local x= x_suggestion or 140+8*number
    local y= y_suggestion or 205
    local frame=0
    local crawling_frame=0

    local input_up=false
    local input_down=false
    local input_left=false
    local input_right=false

    local is_crawling=false

    local is_mining=false
    local is_drilling=false
    local is_shooting=false
    local mining_since=30
    local mining_delay=6
    local shot_since=30
    local mining_damage=10
    local drills_damage=4

    local max_health=3
    local health=max_health
    local hit_since=60

    local was_drilling=false
    local was_shooting=false

    local collision_points_left={}
    local collision_points_right={}
    local collision_points_top={}
    local collision_left=false
    local collision_right=false
    local collision_top=false

    for i=1,6 do
        add(collision_points_left,{x=0,y=0})
        add(collision_points_right,{x=0,y=0})
        add(collision_points_top,{x=0,y=0})
    end

-- INIT END

-- UPDATE START
    -- check what player is currently doing
    local function fetch_inputs()
        local p=number-1

        input_up=btn(2,p) and not btn(3,p)
        input_down=btn(3,p) and not btn(2,p)
        input_left=btn(0,p) and not btn(1,p)
        input_right=btn(1,p) and not btn(0,p)

        is_drilling=btn(4,p) and not btn(5,p) and fuel>0
        is_mining=btn(4,p) and not btn(5,p) and fuel==0
        is_shooting=btn(5,p) and not btn(4,p)
        is_crawling=role=="gunner" and is_shooting or role=="driller" and is_drilling

        -- is_moving_down=btn(3,p) and at_title_screen
        -- is_sprinting=btn(2,p) and not btn(3,p) and playing
        -- is_standing=(
        --     playing and btn(3,p)
        -- ) or (
        --     at_title_screen and not (btn(3,p) or btn(2,p))
        -- )
        -- is_walking=is_moving_up
    end

    local function find_terrain_collision()
        -- update collision point positions
        -- left flank
        for i=1,6 do
            collision_points_left[i].x=x
            collision_points_left[i].y=y+i
        end
        -- right flank
        for i=1,6 do
            collision_points_right[i].x=x+7
            collision_points_right[i].y=y+i
        end
        -- top flank
        for i=1,6 do
            collision_points_top[i].x=x+i
            collision_points_top[i].y=y-1
        end

        -- check if any direction has a collision
        local function check_for_collision(collision_points)
            local color
            for i=1,#collision_points do
                color=pget(collision_points[i].x, collision_points[i].y)
                if color==5 or color==13 then
                    return true
                end
            end
            return false
        end
        collision_left=check_for_collision(collision_points_left)
        collision_right=check_for_collision(collision_points_right)
        collision_top=check_for_collision(collision_points_top)
    end

    local function update_position()
        crawling_frame = (crawling_frame+1)%4
        local can_move_while_crawling = not is_crawling or crawling_frame > 0

        if input_left and can_move_while_crawling and not collision_left then x-=1 end
        if input_right and can_move_while_crawling and not collision_right then x+=1 end

        if not can_move_while_crawling then
            y+=1
        end

        if playing then
            if input_down then y+=1 end
            if input_up and not is_crawling and not collision_top then y-=1 end
            if collision_top then y+=1 end
        elseif at_title_screen then
            if input_up and not collision_top then y-=1 end
            if input_down then y+=1 end
        end
    end

    -- places mined ground under the player, even though
    -- "drilled_ground" is called
    local function mine()
        if mining_since>mining_delay then
            add_drilled_ground(53,x,y-2)
            sfx(-1,number)
            sfx(31,number)
            mining_since=0
        end
    end

    local function shoot()
        if shot_since>shot_delay then
            if ammo>0 then
                fire_bullet(number)
                ammo-=1
                if role=="gunner" then
                    if not was_shooting then
                        sfx(36,number)
                    end
                else
                    sfx(-1,number)
                    sfx(34,number)
                end
            else
                sfx(35,number)
            end
            shot_since=0
        end
    end

    local function drill()
        if fuel>0 then
            add_drilled_ground(52,x,y-2)
            if not was_drilling then
                sfx(30,number)
            end
            fuel-=1
        end
    end

    -- give ammo based on max capacity and cap it
    local function give_resources(percentage)
        ammo=min(ammo+max_ammo*percentage,max_ammo)
        fuel=min(fuel+max_fuel*percentage,max_fuel)
    end

    local function damage(amount)
        if hit_since>30 then
            health-=amount
            sfx(32,number)
            hit_since=0
        end
    end
-- UPDATE END

-- DRAW START
    local function draw_gun()
        pset(x+6,y,6)
        pset(x+6,y+1,6)
        if role=="gunner" then
            pset(x+5,y,6)
            pset(x+7,y,6)
            pset(x+7,y+1,6)
            pset(x+7,y+2,6)
            pset(x+7,y+3,6)
            pset(x+7,y+4,6)
        end
    end

    local function draw_drills()
        pset(x+6,y,5)
        pset(x+6,y+1,5)
        pset(x+5,y,5)
        pset(x+2,y,5)
        pset(x+1,y,5)
        pset(x+1,y+1,5)
    end

    local function draw_pickaxe()
        pset(x+6,y,5)
        pset(x+6,y+1,4)
        pset(x+6,y+2,4)
    end
-- DRAW END

    local function update()
        fetch_inputs()
        find_terrain_collision()
        update_position()

        if is_drilling then drill() else sfx(-1,number) end
        if is_shooting then shoot() elseif role=="gunner" then sfx(-1,number) end
        if is_mining then mine() end
        shot_since+=1
        mining_since+=1
        hit_since+=1
        was_drilling=is_drilling
        was_shooting=is_shooting
    end

    local function draw()
        local is_sprinting = playing and input_up and not collision_top
        local is_walking = not is_sprinting and (
            input_left or input_right or input_up or (
                at_title_screen and input_down
            ) or (
                playing and not input_down
            ) and not collision_top
        )
        if at_death_screen then
            is_sprinting=false
            is_walking=false
        end

        local x_flip=false
        local sprite=role=="driller" and 48 or role=="gunner" and 32 or 34

        -- determine how fast legs should switch
        frame=(frame+1)%16

        if is_walking then
            x_flip=frame>8
            sprite+=1
        elseif is_sprinting then
            x_flip=frame%8>4
            sprite+=1
        end
        if hit_since<=30 then
            pal(10,2)
            pal(3,2)
            pal(8,2)
        end
        spr(sprite,x,y,1,1,x_flip,false)
        pal()
        if is_shooting then draw_gun() end
        if is_drilling then draw_drills() end
        if mining_since<mining_delay*.7 then draw_pickaxe() end
    end

    return {
        update=update,
        draw=draw,
        reposition=function(x_new,y_new) x=x_new; y=y_new end,

        give_resources=give_resources,
        damage=damage,
        give_health=function(amount) health=min(3,health+amount) end,
        give_points=function(amount) points+=amount end,

        -- getters
        x=function() return x end,
        y=function() return y end,
        get_hitbox=function() return {x={x+1,x+6},y={y,y+7}} end,
        get_mining_hitbox=function() return {x={x,x+7},y={y-1,y+3}} end,
        get_damaging_hitbox=function() return {x={x,x+7},y={y-3,y+3}} end,
        is_drilling=function() return is_drilling end,
        is_shooting=function() return is_shooting end,
        is_mining=function() return mining_since<2 end,
        get_role=function() return role end,
        -- is_rns=function() return is_rns end,
        health=function() return health end,
        number=number,
        ammo=function() return ammo end,
        fuel=function() return fuel end,
        points=function() return points end,
        max_ammo=function() return max_ammo end,
        max_fuel=function() return max_fuel end,
        drills_damage=drills_damage,
        mining_damage=mining_damage,
    }
end


