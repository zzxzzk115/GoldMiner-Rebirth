local Outfit = {}
local palettes = {
    {'color_original'}, {'color_blue', 66, 116, 169}, {'color_teal', 47, 151, 132},
    {'color_red', 181, 67, 71}, {'color_violet', 137, 88, 170}, {'color_cream', 215, 199, 153}
}
local original, mask
local sheets = {}
local preference = 'miner-outfit.txt'

function Outfit.unpack(code)
    if type(code) ~= 'number' or code < 0 or code ~= math.floor(code) then return end
    local shirt, pants = math.floor(code / 16) + 1, code % 16 + 1
    if palettes[shirt] and palettes[pants] then return shirt, pants end
end

function Outfit.load()
    if not love.filesystem.getInfo(preference, 'file') then return 0 end
    local saved = love.filesystem.read(preference)
    local code = tonumber(saved)
    return Outfit.unpack(code) and code or 0
end

function Outfit.save(code)
    return love.filesystem.write(preference, tostring(code))
end

function Outfit.cycle(code, part, step)
    local shirt, pants = Outfit.unpack(code)
    if part == 1 then shirt = (shirt - 1 + step) % #palettes + 1
    else pants = (pants - 1 + step) % #palettes + 1 end
    return (shirt - 1) * 16 + pants - 1
end

function Outfit.colorName(index)
    return palettes[index][1]
end

function Outfit.sheet(code)
    if code == 0 then return playerSheet end
    if sheets[code] then return sheets[code] end
    local shirt, pants = Outfit.unpack(code)
    original = original or love.image.newImageData('images/miner_sheet.png')
    mask = mask or love.image.newImageData('images/miner_clothes_mask.png')
    local copy = original:clone()
    copy:mapPixel(function(x, y, r, g, b, a)
        local region = mask:getPixel(x, y)
        if region == 0 then return r, g, b, a end
        local isShirt = region > .75
        local palette = palettes[isShirt and shirt or pants]
        if not palette[2] then return r, g, b, a end
        -- Keep the source shading and alpha on the selected garment.
        local light = (.30 * r + .59 * g + .11 * b) / (isShirt and 153 or 110)
        return math.min(1, palette[2] * light), math.min(1, palette[3] * light), math.min(1, palette[4] * light), a
    end)
    sheets[code] = love.graphics.newImage(copy)
    sheets[code]:setFilter('nearest', 'nearest')
    return sheets[code]
end

return Outfit
