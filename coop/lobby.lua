local i18n = require 'lang'
local Round = require 'coop.round'
local Network = require 'coop.network'
local L = i18n.text
local lobby = {}
local choices = {'coop_create', 'coop_nearby', 'coop_ip', 'menu_back'}
local menuKeys = {dpup = 'up', dpdown = 'down', a = 'return', b = 'return', start = 'return', back = 'escape'}
local playKeys = {dpdown = 'down', a = 'down', b = 'down', dpup = 'up', x = 'up', y = 'up', back = 'space', start = 'escape'}

function lobby:leave()
    if self.net then self.net:close() end
    self.net = nil
    if self.mode == 'ip' then love.keyboard.setTextInput(false) end
end

function lobby:home(message)
    self:leave()
    self.mode, self.selection, self.message = 'home', 1, message
    self.rooms = {}
end

function lobby:enter()
    self:home()
end

function lobby:start(mode, operation, ip)
    self:leave()
    local net, failure = Network.new()
    if net then
        self.net = net
        local ok
        ok, failure = net[operation](net, ip)
        if ok then
            self.mode, self.selection, self.message = mode, 1, nil
            return
        end
    end
    self:home(failure)
end

function lobby:update(dt)
    if not self.net then return end
    local failure = self.net:update(dt)
    if failure then self:home(failure) return end
    if self.net.view then
        self.mode = 'play'
    elseif self.mode == 'browse' then
        local selected = self.rooms[self.selection]
        self.rooms = {}
        for ip in pairs(self.net.rooms) do self.rooms[#self.rooms + 1] = ip end
        table.sort(self.rooms)
        self.selection = math.min(self.selection, #self.rooms + 1)
        for i, ip in ipairs(self.rooms) do
            if ip == selected then self.selection = i end
        end
    end
end

local function validIP(ip)
    if not ip:match('^%d+%.%d+%.%d+%.%d+$') then return false end
    for octet in ip:gmatch('%d+') do
        if #octet > 3 or tonumber(octet) > 255 or (#octet > 1 and octet:sub(1, 1) == '0') then return false end
    end
    return true
end

function lobby:textinput(s)
    if self.mode == 'ip' then
        self.ip = (self.ip .. s:gsub('[^%d.]', '')):sub(1, 15)
        self.message = nil
    end
end

function lobby:keypressed(key)
    if key == 'escape' then
        if self.mode == 'home' then Gamestate.switch(menu) else self:home() end
    elseif self.mode == 'play' then
        local net = self.net
        if net.view.phase ~= 0 then
            if net.slot == 1 and net.view.serial == net.round.serial and (key == 'return' or key == 'j' or key == 'k') then
                net.round:start(net.view.phase == 1)
            end
        elseif key == 'down' or key == 'j' or key == 'k' then net:action('drop')
        elseif key == 'up' or key == 'u' or key == 'i' then net:action('blast')
        elseif key == 'space' then net:action('finish') end
    elseif self.mode == 'ip' then
        if key == 'backspace' then self.ip = self.ip:sub(1, -2)
        elseif key == 'return' or key == 'kpenter' then
            if validIP(self.ip) then self:start('connecting', 'join', self.ip)
            else self.message = 'coop_invalid_ip' end
        end
    elseif self.mode == 'home' or self.mode == 'browse' then
        local count = self.mode == 'home' and #choices or #self.rooms + 1
        if key == 'up' then self.selection = math.max(1, self.selection - 1)
        elseif key == 'down' then self.selection = math.min(count, self.selection + 1)
        elseif key == 'return' or key == 'j' or key == 'k' then
            if self.mode == 'browse' then
                local ip = self.rooms[self.selection]
                if ip then self:start('connecting', 'join', ip) else self:home() end
            elseif self.selection == 1 then self:start('waiting', 'host')
            elseif self.selection == 2 then self:start('browse', 'browse')
            elseif self.selection == 3 then
                self.mode, self.ip, self.message = 'ip', '', nil
                love.keyboard.setTextInput(true)
            else Gamestate.switch(menu) end
        end
    end
end

function lobby:gamepadpressed(joystick, button)
    if joystick ~= gamepad.joystick then return end
    if self.mode == 'play' and self.net.view and self.net.view.phase == 0 then
        self:keypressed(playKeys[button])
    else
        self:keypressed(menuKeys[button])
    end
end

local function printLine(text, y, font, selected, align)
    love.graphics.setFont(font)
    if selected then love.graphics.setColor(1, .83, .22) else love.graphics.setColor(1, 1, 1) end
    love.graphics.printf(text, 19, y, 282, align or 'left')
end

function lobby:draw()
    push:start()
    love.graphics.push('all')
    if self.mode == 'play' and self.net.view then
        Round.draw(self.net.view, self.net.slot)
    else
        love.graphics.draw(backgrounds.LevelB, 0, 0)
        love.graphics.setColor(.13, .08, .035, .95)
        love.graphics.rectangle('fill', 6, 10, 308, 220)
        printLine(L('menu_coop'), 18, uiFont, true, 'center')
        local font = i18n.fonts.dialogue
        if self.mode == 'home' then
            for i, key in ipairs(choices) do
                printLine((self.selection == i and '> ' or '   ') .. L(key), 55 + 25 * (i - 1), uiFont, self.selection == i)
            end
            printLine(L(self.message or 'coop_hint'), 182, font, false)
        elseif self.mode == 'browse' then
            printLine(L('coop_nearby'), 51, uiFont, true)
            if #self.rooms == 0 then printLine(L('coop_search'), 81, font, false) end
            local first = math.max(1, self.selection - 3)
            for i = first, math.min(first + 3, #self.rooms + 1) do
                local prefix = self.selection == i and '> ' or '   '
                printLine(prefix .. (self.rooms[i] or L('menu_back')), (#self.rooms == 0 and 103 or 78) + (i - first) * 22,
                    uiFont, self.selection == i)
            end
        elseif self.mode == 'waiting' then
            printLine(L('coop_wait'), 67, uiFont, true, 'center')
            printLine(L('coop_find_hint'), 102, font, false, 'center')
            printLine(table.concat(self.net.addresses, '  '), 134, font, false, 'center')
        elseif self.mode == 'connecting' then
            printLine(L('coop_connecting'), 83, uiFont, true, 'center')
        elseif self.mode == 'ip' then
            printLine(L('coop_ip'), 62, uiFont, true)
            printLine(self.ip .. '_', 97, uiFont, false)
            printLine(L(self.message or 'coop_ip_hint'), 139, font, false)
        end
        if self.mode ~= 'home' then printLine(L(gamepad.active and 'coop_back_pad' or 'coop_back_key'), 207, font, false) end
    end
    love.graphics.pop()
    push:finish()
end

return lobby
