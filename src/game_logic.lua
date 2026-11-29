

-- this file houses the entire logic for the game

obstacle_spawn_rate=.2
obstacle_growth_rate=.03
obstacle_variety=2
obstacle_ratios={
    {15,1},
    {1,2},
}

resource_spawn_rate=.01
resource_growth_rate=0
resource_variety=3
resource_ratios={
    {1,"gold"},
    {1,"nitra"},
    {1,"red_sugar"},
}

creature_spawn_rate=.06
creature_growth_rate=.02
creature_variety=9
creature_ratios={
    {2,loot_bug},
    {.01,egg},
    {1,cave_angel},
    {10,grunt},
    {1,praetorian},
    {2,slasher},
    {1,mactera},
    {.5,menace},
    {1,oppressor},
}

function get_distance() return (timer/5) end

local function set_difficulty(difficulty)
    if at_title_screen then
        if difficulty==1 then
            obstacle_spawn_rate=.08
            resource_spawn_rate=.03
            creature_spawn_rate=.04
            obstacle_growth_rate=.02
            creature_growth_rate=.01
            creature_variety=4
        elseif difficulty==2 then
            creature_spawn_rate=.04
            creature_growth_rate=.01
            creature_variety=5
        elseif difficulty==3 then
            creature_variety=7
        -- elseif difficulty==4 then
        elseif difficulty==5 then
            resource_variety=2
        end
        creature_spawn_params=generate_spawn_params(
            creature_ratios,creature_variety
        )
        obstacle_spawn_params=generate_spawn_params(
            obstacle_ratios,obstacle_variety
        )
        resource_spawn_params=generate_spawn_params(
            resource_ratios,resource_variety
        )
        at_title_screen=false
        playing=true
        hazard=difficulty
        dset(13,difficulty)
        music(-1,0,0)
        music(1,0,0)
    end
end

local function mine_resources(player)
    local resource,res_hitbox,mining_hitbox
    if player.is_drilling() or player.is_mining() then
        mining_hitbox=player.get_mining_hitbox()
        for i=resources.size(),1,-1 do
            resource=resources.get(i)
            res_hitbox=get_resource_hitbox(resource)
            if are_colliding(res_hitbox,mining_hitbox) then
                local res_type=resource.res_type
                if res_type=="red_sugar" then
                    player.give_health(1)
                    resources.deletei(i)
                elseif res_type=="nitra" then
                    player.give_resources(.5)
                    resources.deletei(i)
                elseif res_type=="gold" then
                    player.give_points(100)
                    resources.deletei(i)
                elseif res_type=="class" then
                    players[player.number] = new_player(
                        player.number,
                        resource.value,
                        player.x(),
                        player.y()
                    )
                    -- player.change_role(resource.value)
                elseif res_type=="number" then
                    set_difficulty(resource.value)
                end
                sfx(38,3)
            end
        end
    end
end

local function damage_creatures()
    local creature_box,bullet_box,melee_box
    local creature,bullet,player_damage

    -- get drills hitbox if player is drilling, else assign meaningless
    -- hitbox that can never collide

    for i=1,creatures.size() do
        creature=creatures.get(i)
        creature_box=get_creature_hitbox(creature)
        for j=bullets.size(),1,-1 do
            bullet=bullets.get(j)
            bullet_box=get_bullet_hitbox(bullet)
            if are_colliding(bullet_box, creature_box) then
                creature.damage(bullet.damage,bullet.owner)
                if not bullet.piercing then
                    bullets.deletei(j)
                end
            end
        end

        -- TODO: recalculating this all the time is not ideal,
        -- find better solution
        for player in all(players) do
            if player.is_drilling() then
                melee_box=player.get_damaging_hitbox()
                player_damage=player.drills_damage
            elseif player.is_mining() then
                melee_box=player.get_damaging_hitbox()
                player_damage=player.mining_damage
            else
                melee_box={x={3,4},y={3,4}}
                player_damage=0
            end
            if are_colliding(creature_box,melee_box) then
                creature.damage(player_damage,player)
            end
        end
    end
end

local function damage_player(player)
    local player_box,spit_box,creature_box
    local spit,creature

    player_box=player.get_hitbox()

    for i=spits.size(),1,-1 do
        spit=spits.get(i)
        spit_box=get_spit_hitbox(spit)
        if are_colliding(player_box,spit_box) then
            player.damage(spit.damage)
            if not spit.persists then
                spits.deletei(i)
            end
        end
    end

    for i=creatures.size(),1,-1 do
        creature=creatures.get(i)
        creature_box=get_creature_hitbox(creature)
        if are_colliding(player_box,creature_box) then
            if creature.creature_damage>0 then
                player.damage(creature.creature_damage)
            end
        end
    end
end

function update_game()
    for player in all(players) do
        mine_resources(player)
        damage_player(player)
    end
    damage_creatures()

    if hazard==1 and timer%128==0 then
        for player in all(players) do
            player.give_resources(.1)
        end
    end
    if playing then
        if rnd()<creature_spawn_rate then
            spawn_creature()
        end
        if rnd()<obstacle_spawn_rate then
            spawn_obstacle()
        end
        if rnd()<resource_spawn_rate then
            spawn_resource()
        end
        if hazard==5 and stat(54)>=24 and stat(54)<=39 and rnd()<creature_spawn_rate then
            spawn_creature()
        end
        timer+=1
        if timer%640==0 then
            creature_spawn_rate+=creature_growth_rate
            obstacle_spawn_rate+=obstacle_growth_rate
            resource_spawn_rate+=resource_growth_rate
        end
    end
    for player in all(players) do
        if player.health()<=0 then
            playing=false
            at_death_screen=true
        end
    end
end


