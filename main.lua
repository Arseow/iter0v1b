Camera = require("hump.camera")
Timer = require "hump.timer"
local windowWidth, windowHeight = love.graphics.getDimensions()
function math.dist(x1,y1, x2,y2) return ((x2-x1)^2+(y2-y1)^2)^0.5 end

function love.load()
    playa = love.graphics.newImage("assets/player.png")
    bg = love.graphics.newImage("assets/bg.png")
    bushki = {love.graphics.newImage("assets/1.png"), love.graphics.newImage("assets/2.png"), 
    love.graphics.newImage("assets/3.png"), love.graphics.newImage("assets/4.png"), love.graphics.newImage("assets/5.png"),
    love.graphics.newImage("assets/6.png"), love.graphics.newImage("assets/7.png"), love.graphics.newImage("assets/8.png"), 
    love.graphics.newImage("assets/9.png"), love.graphics.newImage("assets/10.png")}
    boom = love.audio.newSource( "assets/boom.wav", "static" )
    bgW = bg:getWidth()
    bgH = bg:getHeight()
    love.graphics.setNewFont(12)
    love.graphics.setColor(0,0,0)
    camera = Camera(0, 0)
    
    enemies = {}


    for i = 1, 100 do
        x, y = love.math.random(1, 1000), love.math.random(1, 1000)
        table.insert(enemies, {x, y, love.math.random(1, 9), 0, 10})
            -- print(x)
            -- print(y)
    end
end

local dir = {windowWidth/2 - 10, windowHeight/2 + 10, 1}
local player_stats = {100, 1000}
local position = {{0, 0}}
local rot = 0
local lost = false

function follow(x, y)
    -- dt = love.timer.getAverageDelta( )
    dt = 0.0066
    local left, right = false, false

    if enemies[x][1] < dir[1] then 					
	    enemies[x][1] = enemies[x][1] + (20 * 2.5 * dt)
        enemies[x][4] = math.rad(90)
        right = true
        left = false
    end
 
    if enemies[x][1] > dir[1] then 						
	    enemies[x][1] = enemies[x][1] - (20 * 2.5 * dt)
        enemies[x][4] = math.rad(-90)
        left = true
        right = false
    end
 
    if enemies[x][2] < dir[2] then 						
	    enemies[x][2] = enemies[x][2] + (20 * 2.5 * dt)
        if left then
            enemies[x][4] = math.rad(-135)
        elseif right then
            enemies[x][4] = math.rad(135)
        end
    end
 
    if enemies[x][2] > dir[2] then 					
	    enemies[x][2] = enemies[x][2] - (20 * 2.5 * dt)
        if left then
            enemies[x][4] = math.rad(-45)
        elseif right then
            enemies[x][4] = math.rad(45)
        end
    end
end

local shaking = false
local shakingtime = 0

function clear()
    for index, value in ipairs(enemies) do
        if value[5] <= 0 then
            table.remove(enemies, index)
        end
    end
end

function love.update()
    if player_stats[1] < 0 then
        lost = true
        return
    end

    local delta = love.timer.getAverageDelta( )
    if delta > 0.1 then
        delta = 0.066
    end
    Timer.update(delta)
    if love.keyboard.isDown('w') then
        dir[2] = dir[2] - 5
        rot = math.rad(360)
    elseif love.keyboard.isDown('a') then
        rot = math.rad(-90)
        dir[1] = dir[1] - 5
    elseif love.keyboard.isDown('s') then
        dir[2] = dir[2] + 5
        rot = math.rad(180)
    elseif love.keyboard.isDown('d') then
        rot = math.rad(90)
        dir[1] = dir[1] + 5
    end

    

    if love.keyboard.isDown('e') then
        if player_stats[2] > 0 then
            dir[3] = dir[3] + 1 * delta
        end
    else
        if dir[3] > 1 then
            dir[3] = dir[3] - 5 * delta
            shakingtime = shakingtime + 0.05
        elseif dir[3] < 1 then
            player_stats[2] = player_stats[2] - 50/shakingtime
            dir[3] = 1
            shaking = true
            local orig_x, orig_y = camera:position()
            Timer.during(shakingtime, function()
                camera:lookAt(orig_x + math.random(-2,2), orig_y + math.random(-2,2))
            end, function()
                -- reset camera position
                shaking = false
                camera:lookAt(orig_x, orig_y)
            end)

            for i = 1, #enemies do
                if math.dist(enemies[i][1], enemies[i][2], dir[1], dir[2]) < 200 * shakingtime then
                    enemies[i][5] = enemies[i][5] - 10
                end
            end

            shakingtime = 0
            love.audio.play(boom)
            
        end
    end
    
    for i = 1, #enemies do
        dist = math.dist(enemies[i][1], enemies[i][2], dir[1], dir[2])
        if dist < 50 then
            player_stats[1] = player_stats[1] - 0.1
        end

        if dist < 250 then
            follow(i, dir)
        end
    end

    Timer.during(2, function()
        if player_stats[2] > 999 then
            return
        end
        player_stats[2] = player_stats[2] + 0.05
    end)

    clear()

    -- camera:lockPosition(dir[1], dir[2])
    if shaking == false then
        camera:lookAt(dir[1], dir[2])
    end
    
end

function love.draw()
    camera:attach()

    if lost then
        love.graphics.print("You lost :(", dir[1], dir[2])
        camera:detach()
        return
    end

    local pos = {0, 0}

    
    for i = 1, windowHeight/bgH + 100 do
        for j = 1, windowWidth/bgW + 100 do
            love.graphics.draw(bg, pos[1], pos[2])
            pos[1] = bgW * j
        end

        pos[2] = bgH * i
        pos[1] = 0
    end
    love.graphics.setColor(1, 1, 1, 1)
    for i = 1, #enemies do
        if enemies[i][5] > 0 then
            love.graphics.draw(bushki[enemies[i][3]], enemies[i][1], enemies[i][2], enemies[i][4], 1, 1, bushki[enemies[i][3]]:getWidth()/2, bushki[enemies[i][3]]:getHeight()/2)
        end
    end

    love.graphics.draw(playa, dir[1], dir[2], rot, dir[3], dir[3], playa:getWidth()/2, playa:getHeight()/2)
    love.graphics.print("Your Health Level: " .. player_stats[1], 0, -100)
    love.graphics.print("Your Tiredness Level: " .. player_stats[2], 0, -50)
    camera:detach()
end