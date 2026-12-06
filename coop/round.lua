-- Only the room owner advances the simulation. Both screens draw the same view.
local Round = {}
Round.__index = Round
local i18n = require 'lang'
local origin = {90, 225}
local colors = {{1, .85, .18}, {.35, .9, 1}}

function Round.new()
    return setmetatable({serial = 0}, Round)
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
            moving = h.isGrabing or h.isBacking, blast = h.explosiveFX.isActive}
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

local function label(font, text, x, y, color)
    love.graphics.setColor(color)
    love.graphics.setFont(font)
    love.graphics.print(text, x, y)
    love.graphics.setColor(1, 1, 1)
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
    for _, x in ipairs(origin) do love.graphics.draw(top, entrance, x - 32, 0) end
end

function Round.draw(v, slot)
    local L = i18n.text
    local board = levels[Round.boardKey(v.level, v.variant)]
    drawTop()
    love.graphics.draw(backgrounds[board.type], 0, 40)
    for i, o in ipairs(v.objects) do drawObject(board.entities[i].type, o, v.miners) end
    for i, p in ipairs(v.miners) do
        local x = origin[i]
        love.graphics.setColor(colors[i])
        love.graphics.line(x, 30, p.x, p.y)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(playerSheet, playerQuads[p.frame], x + 7, 39, 0, 1, 1, PLAYER_WIDTH / 2, PLAYER_HEIGHT)
        love.graphics.draw(hookSheet, hookQuads[p.claw], p.x, p.y, math.rad(p.angle), 1, 1, HOOK_WIDTH / 2, 0)
        if p.blast then love.graphics.draw(explosiveFXSheet, explosiveFXQuads[2], p.x, p.y, 0, 1, 1, 32, 32) end
        label(gameFont, 'P' .. i .. (i == slot and '*' or ''), x - 49, 24, COLOR_BLACK)
    end
    local hud = i18n.fonts.hud
    local total = v.miners[1].money + v.miners[2].money
    label(hud, L('hud_money') .. ' $' .. total, 3, 2, COLOR_BLACK)
    label(hud, L('hud_goal') .. ' $' .. v.goal, 3, 13, COLOR_BLACK)
    label(hud, L('hud_time') .. v.time, 262, 2, COLOR_BLACK)
    label(hud, L('hud_level') .. v.level, 262, 13, COLOR_BLACK)
    if v.miners[slot].dynamite > 0 then
        love.graphics.draw(sprites.DynamiteUI, 139, 16)
        label(gameFont, 'x' .. v.miners[slot].dynamite, 146, 15, COLOR_BLACK)
    end
    if v.phase == 0 and total >= v.goal then
        local hint = L(gamepad.active and 'hud_skip_pad' or 'hud_skip_key')
        local width = hud:getWidth(hint)
        local x = math.floor((VIRTUAL_WIDTH - width) / 2)
        love.graphics.setColor(.13, .08, .035, .9)
        love.graphics.rectangle('fill', x - 4, 222, width + 8, 16)
        label(hud, hint, x, 223, COLOR_YELLOW)
    elseif v.phase ~= 0 then
        love.graphics.setColor(.08, .055, .02, .93)
        love.graphics.rectangle('fill', 4, 78, 312, 84)
        love.graphics.setColor(1, .85, .18)
        love.graphics.setFont(uiFont)
        love.graphics.printf(L(v.phase == 1 and 'coop_won' or 'coop_lost'), 6, 82, 308, 'center')
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf('$' .. total .. ' / $' .. v.goal, 6, 105, 308, 'center')
        local key = slot == 2 and 'coop_wait_host' or (v.phase == 1 and 'coop_next' or 'coop_retry')
        love.graphics.setFont(i18n.fonts.dialogue)
        love.graphics.printf(L(key), 6, 139, 308, 'center')
    end
end

return Round
