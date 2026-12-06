-- Only the room owner advances the simulation. Both screens draw the same view.
local Round = {}
Round.__index = Round
local i18n = require 'lang'
local Outfit = require 'coop.outfit'
local Gear = require 'coop.gear'
local origin = {90, 225}
local noticeX = {68, 194}

function Round.new(hostOutfit, guestOutfit)
    return setmetatable({serial = 0, outfits = {hostOutfit, guestOutfit}}, Round)
end

function Round:start(advance)
    if advance then
        self.level = self.level + 1
        self.miners[1].level = self.level
    else
        self.level = 1
        self.miners = {Player(), Player()}
    end
    self.serial = self.serial + 1
    self.variant = math.random(3)
    self.goal = self.miners[1]:updateGoal()
    self.phase, self.time = 0, 60
    self.hooks = {}
    for i, miner in ipairs(self.miners) do
        miner:reset()
        miner.isUsingDynamite = false
        miner.strengthNotice = 0
        miner.currentAnimation = playerIdleAnimation
        self.hooks[i] = Hook(miner, origin[i])
        if i == 2 then
            self.hooks[i].angle = HOOK_MIN_ANGLE
        end
    end
    self.entities = {}
    levels.loadLevel(Round.boardKey(self.level, self.variant), self.entities)
end

function Round.boardKey(level, variant)
    local map = level <= 3 and level or (level - 3) % 7 + 3
    return 'L' .. map .. '_' .. variant
end

function Round:total()
    return self.miners[1].money + self.miners[2].money
end

function Round:action(slot, action, aim)
    if self.phase ~= 0 then return end
    local hook = self.hooks[slot]
    if action == 'drop' and not hook.isGrabing and not hook.isBacking and not hook.isStopMoving then
        -- Accept the angle displayed on the guest's most recent LAN frame.
        if aim and math.abs(aim - hook.angle) <= 12 then hook.angle = aim end
        hook.isGrabing = true
        sounds.GrabStart:play()
    elseif action == 'blast' then
        self.miners[slot]:tryUseDynamite(hook)
    elseif action == 'finish' and self:total() >= self.goal then
        self.phase = 1
    end
end

function Round:update(dt)
    if self.phase ~= 0 then return end
    for i, miner in ipairs(self.miners) do
        miner:update(dt)
        self.hooks[i]:update(dt)
        if miner.strengthNotice > 0 then
            miner.strengthNotice = math.max(0, miner.strengthNotice - dt)
            if not miner.isUsingDynamite and not self.hooks[i].isGrabing then
                miner.currentAnimation = miner.strengthNotice > 0 and playerStrengthenAnimation or playerIdleAnimation
            end
        end
    end
    for _, entity in ipairs(self.entities) do entity:update(dt, self.hooks, self.entities) end
    self.time = math.max(0, self.time - dt)
    if self.time == 0 then self.phase = self:total() >= self.goal and 1 or 2 end
end

function Round:view()
    local v = {serial = self.serial, level = self.level, variant = self.variant, phase = self.phase,
        time = math.ceil(self.time), goal = self.goal, miners = {}, objects = {}}
    for i, h in ipairs(self.hooks) do
        local p = self.miners[i]
        v.miners[i] = {money = p.money, dynamite = p.dynamiteCount, frame = p.currentAnimation:getCurrentFrame(),
            angle = h.angle, x = h.destPos.x, y = h.destPos.y, claw = h.currentAnimation:getCurrentFrame(),
            moving = h.isGrabing or h.isBacking, blast = h.explosiveFX.isActive,
            blastFrame = h.explosiveFX.animation:getCurrentFrame(), blastX = h.explosiveFX.pos.x, blastY = h.explosiveFX.pos.y,
            outfit = self.outfits[i], strengthLife = p.strengthNotice / p.strengthNoticeDuration,
            bonus = h.isShowBonus and p.currentBonus or 0}
    end
    for i, e in ipairs(self.entities) do
        local owner = 0
        if e.heldBy then owner = e.heldBy == self.hooks[1] and 1 or 2 end
        v.objects[i] = {x = e.pos.x, y = e.pos.y, active = e.isActive, owner = owner,
            frame = e.currentAnimation and e.currentAnimation:getCurrentFrame() or 1,
            left = e.dirVec and e.dirVec.x < 0, exploded = e.isExplode or false}
    end
    return v
end

local function drawObject(kind, o, miners)
    if not o.active then return end
    local config = entityConfig[kind]
    local angle = o.owner > 0 and math.rad(miners[o.owner].angle) or 0
    if config.sheet then
        love.graphics.draw(config.sheet, config.quads[o.frame], o.x, o.y, angle,
            o.left and 1 or -1, 1, config.width / 2, config.height / 2)
    else
        local sprite = sprites[kind]
        if kind == 'TNT' and (o.exploded or o.owner > 0) then sprite = sprites.TNT_Destroyed end
        local ox, oy = 0, 0
        if o.owner > 0 then ox, oy = sprite:getWidth() / 2, sprite:getHeight() / 3 end
        love.graphics.draw(sprite, o.x, o.y, angle, 1, 1, ox, oy)
        if o.exploded then love.graphics.draw(biggerExplosiveFXSheet, biggerExplosiveFXQuads[2],
            o.x, o.y, 0, 1, 1, BIGGER_EXPLOSIVE_FX_WIDTH / 2, BIGGER_EXPLOSIVE_FX_HEIGHT / 2) end
    end
end

-- The original header has one mine entrance. Repeat it behind each miner.
local entrance, plainTop
local function drawTop()
    local top = backgrounds.LevelCommonTop
    if not entrance then
        local w, h = top:getDimensions()
        entrance = love.graphics.newQuad(128, 0, 72, h, w, h)
        plainTop = love.graphics.newQuad(114, 0, 1, h, w, h)
    end
    love.graphics.draw(top)
    love.graphics.draw(top, plainTop, 128, 0, 0, 72, 1)
    for _, x in ipairs(origin) do love.graphics.draw(top, entrance, x - 12, 0, 0, .5, 1) end
end

local function drawStat(key, value, color, x, y, width)
    local name = i18n.text(key)
    local font = i18n.coopHud
    local scale = math.min(1, width / font:getWidth(name .. value))
    love.graphics.print({COLOR_DEEP_ORANGE, name, color, value}, x, y, 0, scale, 1)
end

local function drawMinerTag(p, slot, localSlot, x, y)
    Gear.drawSwatch(slot, x, y + 2)
    x = x + 7
    if slot == 1 then
        love.graphics.draw(sprites.HostCrown, x, y + 1)
        x = x + sprites.HostCrown:getWidth() + 1
    end
    local name = 'P' .. slot .. (localSlot == slot and '*' or '')
    love.graphics.print({COLOR_BLACK, name}, x, y)
    if p.dynamite > 0 then
        x = x + i18n.coopHud:getWidth(name) + 2
        love.graphics.draw(sprites.DynamiteUI, x, y)
        love.graphics.print({COLOR_BLACK, tostring(p.dynamite)}, x + sprites.DynamiteUI:getWidth() + 1, y)
    end
end

local function drawPickup(p, slot)
    local x = noticeX[slot]
    if p.strengthLife > 0 then
        -- The full 64x25 burst rises from the miner's face to the top edge.
        local y = math.floor(14 * p.strengthLife + .5)
        local alpha = math.min(1, p.strengthLife * 4)
        love.graphics.setColor(1, 1, 1, alpha)
        if i18n.current == 'en' then
            love.graphics.draw(sprites['Strength!'], x, y)
        else
            love.graphics.draw(sprites.StrengthBurst, x, y)
            love.graphics.setColor(.14, .34, .045, alpha)
            love.graphics.printf(i18n.text('hud_strength'), x, y + 7, 64, 'center')
        end
        love.graphics.setColor(1, 1, 1)
    elseif p.bonus > 0 then
        love.graphics.printf({COLOR_GREEN, '+$' .. p.bonus}, x, 3, 64, 'center')
    end
end

local function drawHud(v, slot, total)
    -- The two 64px gaps belong to the miners and their floating pickup art.
    -- Restore the three text columns after all ropes, hooks and explosions.
    local top = backgrounds.LevelCommonTop
    love.graphics.draw(top, plainTop, 2, 0, 0, 66, 1)
    love.graphics.draw(top, plainTop, 132, 0, 0, 62, 1)
    love.graphics.draw(top, plainTop, 258, 0, 0, 60, 1)
    love.graphics.setFont(i18n.coopHud)
    drawStat('hud_money', ' $' .. total, COLOR_GREEN, 3, 1, 64)
    drawStat('hud_goal', ' $' .. v.goal, COLOR_GREEN, 3, 12, 64)
    drawStat('hud_time', tostring(v.time), COLOR_ORANGE, 260, 1, 57)
    drawStat('hud_level', tostring(v.level), COLOR_ORANGE, 260, 12, 57)
    for i, p in ipairs(v.miners) do
        drawMinerTag(p, i, slot, i == 1 and 3 or 260, 24)
        if v.phase == 0 then drawPickup(p, i) end
    end
    if v.phase == 0 and total >= v.goal then
        local hint = i18n.text(gamepad.active and 'coop_skip_pad' or 'coop_skip_key')
        local first, second = hint:match('(.-)\n(.+)')
        love.graphics.printf({COLOR_ORANGE, first}, 132, 3, 62, 'center')
        love.graphics.printf({COLOR_ORANGE, second}, 132, 15, 62, 'center')
    end
end

function Round.draw(v, slot)
    local L = i18n.text
    local board = levels[Round.boardKey(v.level, v.variant)]
    drawTop()
    love.graphics.draw(backgrounds[board.type], 0, 40)
    for i, o in ipairs(v.objects) do drawObject(board.entities[i].type, o, v.miners) end
    for i, p in ipairs(v.miners) do Gear.drawRope(i, origin[i], 30, p.x, p.y) end
    for i, p in ipairs(v.miners) do
        local x = origin[i]
        love.graphics.draw(Outfit.sheet(p.outfit), playerQuads[p.frame], x + 7, 39, 0, 1, 1, PLAYER_WIDTH / 2, PLAYER_HEIGHT)
        Gear.drawHook(i, p)
        if p.blast then love.graphics.draw(explosiveFXSheet, explosiveFXQuads[p.blastFrame], p.blastX, p.blastY, math.rad(p.angle), 1, 1,
            EXPLOSIVE_FX_WIDTH / 2, EXPLOSIVE_FX_HEIGHT / 2) end
    end
    local total = v.miners[1].money + v.miners[2].money
    drawHud(v, slot, total)
    if v.phase ~= 0 then
        love.graphics.draw(sprites.Panel, (VIRTUAL_WIDTH - sprites.Panel:getWidth()) / 2, 60)
        love.graphics.setFont(uiFont)
        love.graphics.printf({COLOR_YELLOW, L(v.phase == 1 and 'coop_won' or 'coop_lost')}, 34, 69, 252, 'center')
        love.graphics.printf({COLOR_GREEN, '$' .. total .. ' / $' .. v.goal}, 34, 99, 252, 'center')
        local key = slot == 2 and 'coop_wait_host' or (v.phase == 1 and 'coop_next' or 'coop_retry')
        love.graphics.setFont(i18n.coopBody)
        love.graphics.printf({COLOR_YELLOW, L(key)}, 34, 144, 252, 'center')
    end
end

return Round
