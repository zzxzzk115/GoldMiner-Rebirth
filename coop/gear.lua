local Gear = {}
local styles = {
    {edge = {.36, .16, .04}, rope = {1, .62, .17}, metal = {1, .84, .48}},
    {edge = {.05, .23, .37}, rope = {.24, .84, .94}, metal = {.69, .96, 1}}
}
local sheets = {}

local function hookSheetFor(slot)
    if sheets[slot] then return sheets[slot] end
    local style = styles[slot]
    local data = love.image.newImageData('images/hook_sheet.png')
    data:mapPixel(function(_, _, grey, g, b, alpha)
        local shade = math.min(1, grey * 1.7)
        return style.edge[1] + (style.metal[1] - style.edge[1]) * shade,
            style.edge[2] + (style.metal[2] - style.edge[2]) * shade,
            style.edge[3] + (style.metal[3] - style.edge[3]) * shade, alpha
    end)
    sheets[slot] = love.graphics.newImage(data)
    sheets[slot]:setFilter('nearest', 'nearest')
    return sheets[slot]
end

function Gear.drawRope(slot, x, y, tipX, tipY)
    love.graphics.setLineStyle('rough')
    love.graphics.setColor(styles[slot].edge)
    love.graphics.setLineWidth(3)
    love.graphics.line(x, y, tipX, tipY)
    love.graphics.setColor(styles[slot].rope)
    love.graphics.setLineWidth(1)
    love.graphics.line(x, y, tipX, tipY)
    love.graphics.setColor(1, 1, 1)
end

function Gear.drawHook(slot, p)
    love.graphics.draw(hookSheetFor(slot), hookQuads[p.claw], p.x, p.y, math.rad(p.angle), 1, 1, HOOK_WIDTH / 2, 0)
end

function Gear.drawSwatch(slot, x, y)
    love.graphics.setColor(styles[slot].edge)
    love.graphics.rectangle('fill', x, y, 5, 7)
    love.graphics.setColor(styles[slot].rope)
    love.graphics.rectangle('fill', x + 1, y + 1, 3, 5)
    love.graphics.setColor(1, 1, 1)
end

return Gear
