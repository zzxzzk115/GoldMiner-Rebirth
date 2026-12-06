local Round = require 'coop.round'
local Outfit = require 'coop.outfit'
local protocol = {}
local header, miner, object = '<I4I4BBI4B', '<I4BBi2i2i2BBBi2i2BBI4', '<i2i2BBBB'
local headerSize = love.data.getPackedSize(header)
local minerSize = love.data.getPackedSize(miner)
local objectSize = love.data.getPackedSize(object)

local function scaled(n, scale)
    return math.floor(n * scale + .5)
end

function protocol.encode(v)
    local chunks = {'S', love.data.pack('string', header, v.serial, v.level, v.variant, v.phase, v.goal, v.time)}
    for _, p in ipairs(v.miners) do
        chunks[#chunks + 1] = love.data.pack('string', miner, p.money, p.dynamite, p.frame,
            scaled(p.angle, 100), scaled(p.x, 8), scaled(p.y, 8), p.claw, p.moving and 1 or 0, p.blast and p.blastFrame or 0,
            scaled(p.blastX, 8), scaled(p.blastY, 8), p.outfit, scaled(p.strengthLife, 255), p.bonus)
    end
    for _, o in ipairs(v.objects) do
        chunks[#chunks + 1] = love.data.pack('string', object, scaled(o.x, 8), scaled(o.y, 8),
            o.active and 1 or 0, o.owner, o.frame, (o.left and 1 or 0) + (o.exploded and 2 or 0))
    end
    return table.concat(chunks)
end

function protocol.decode(data)
    if #data < 1 + headerSize or data:sub(1, 1) ~= 'S' then return end
    local serial, level, variant, phase, goal, time, pos = love.data.unpack(header, data, 2)
    if serial < 1 or level < 1 or variant < 1 or variant > 3 or phase > 2 or time > 60 then return end
    local board = levels[Round.boardKey(level, variant)]
    if not board or #data ~= headerSize + 1 + 2 * minerSize + #board.entities * objectSize then return end
    local v = {serial = serial, level = level, variant = variant, phase = phase,
        goal = goal, time = time, miners = {}, objects = {}}
    for i = 1, 2 do
        local money, dynamite, frame, angle, x, y, claw, moving, blastFrame, blastX, blastY, outfit, strength, bonus, nextPos = love.data.unpack(miner, data, pos)
        if not Outfit.unpack(outfit) or blastFrame > #explosiveFXQuads then return end
        if frame < 1 or frame > #playerQuads or claw < 1 or claw > #hookQuads or math.abs(angle) > 9000 then return end
        v.miners[i] = {money = money, dynamite = dynamite, frame = frame, angle = angle / 100,
            x = x / 8, y = y / 8, claw = claw, moving = moving == 1, blast = blastFrame > 0,
            blastFrame = blastFrame, blastX = blastX / 8, blastY = blastY / 8,
            outfit = outfit, strengthLife = strength / 255, bonus = bonus}
        pos = nextPos
    end
    for i, e in ipairs(board.entities) do
        local x, y, active, owner, frame, flags, nextPos = love.data.unpack(object, data, pos)
        local quads = entityConfig[e.type].quads
        if owner > 2 or frame < 1 or (quads and frame > #quads) or flags > 3 then return end
        v.objects[i] = {x = x / 8, y = y / 8, active = active == 1, owner = owner, frame = frame,
            left = flags % 2 == 1, exploded = flags >= 2}
        pos = nextPos
    end
    return v
end

return protocol
