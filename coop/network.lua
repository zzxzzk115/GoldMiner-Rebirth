local Round = require 'coop.round'
local protocol = require 'coop.protocol'
local Outfit = require 'coop.outfit'
local Network = {}
Network.__index = Network

local discoveryPort, gamePort = 38450, 38451
local query, offer = 'GoldMinerLAN/2 find', 'GoldMinerLAN/2 room'
local version = 0x474D0200
local commands = {drop = 'D', blast = 'B', finish = 'F'}
local actions = {D = 'drop', B = 'blast', F = 'finish'}

function Network.new(outfit)
    local okSocket, socket = pcall(require, 'socket')
    local okEnet, enet = pcall(require, 'enet')
    if not okSocket or not okEnet then return nil, 'coop_unavailable' end
    return setmetatable({outfit = outfit, socket = socket, enet = enet, rooms = {}, clock = 0, nextQuery = 0}, Network)
end

function Network:close()
    if self.peer then self.peer:disconnect_now() end
    if self.udp then self.udp:close() end
    self.udp, self.peer, self.transport, self.round, self.view = nil, nil, nil, nil, nil
    -- Lua-ENet releases a host's bound port when its userdata is collected.
    collectgarbage('collect')
end

local function datagram(self, port)
    local udp = (self.socket.udp4 or self.socket.udp)()
    if not udp then return end
    udp:settimeout(0)
    if udp:setsockname('*', port) then return udp end
    udp:close()
end

function Network:host()
    self.slot = 1
    local ok, transport = pcall(self.enet.host_create, '*:' .. gamePort, 2, 1)
    if not ok or not transport then return nil, 'coop_host_error' end
    self.transport = transport
    self.udp = datagram(self, discoveryPort)
    if not self.udp then return nil, 'coop_host_error' end
    local name = self.socket.dns.gethostname()
    self.addresses = {}
    for _, addr in ipairs(name and self.socket.dns.getaddrinfo(name) or {}) do
        if addr.family == 'inet' and addr.addr ~= '127.0.0.1' then
            self.addresses[#self.addresses + 1] = addr.addr
        end
    end
    return true
end

function Network:browse()
    self.udp = datagram(self, 0)
    if not self.udp or not self.udp:setoption('broadcast', true) then return nil, 'coop_search_error' end
    return true
end

function Network:join(ip)
    self.slot = 2
    self.transport = self.enet.host_create(nil, 1, 1)
    if not self.transport then return nil, 'coop_connect_error' end
    self.peer = self.transport:connect(ip .. ':' .. gamePort, 1, version + self.outfit)
    if not self.peer then return nil, 'coop_connect_error' end
    self.peer:timeout(16, 2000, 6000)
    return true
end

function Network:discovery()
    if not self.udp then return end
    if self.slot ~= 1 and self.clock >= self.nextQuery then
        self.udp:sendto(query, '255.255.255.255', discoveryPort)
        self.nextQuery = self.clock + .75
    end
    for i = 1, 16 do
        local data, ip, port = self.udp:receivefrom(64)
        if not data then break end
        if self.slot == 1 then
            if not self.peer and data == query then self.udp:sendto(offer, ip, port) end
        elseif data == offer and tonumber(port) == discoveryPort then
            self.rooms[ip] = self.clock
        end
    end
    for ip, seen in pairs(self.rooms) do
        if self.clock - seen > 3 then self.rooms[ip] = nil end
    end
end

function Network:action(action)
    if not self.view or self.view.phase ~= 0 then return end
    if self.slot == 1 then
        self.round:action(1, action)
    else
        local aim = math.floor(self.view.miners[2].angle * 100 + .5)
        self.peer:send(string.format('%s:%d:%d', commands[action], self.view.serial, aim))
    end
end

function Network:event(e)
    if e.type == 'connect' then
        if self.slot == 1 then
            local guestOutfit = e.data - version
            if self.peer or not Outfit.unpack(guestOutfit) then
                e.peer:disconnect_now(1)
            else
                self.peer = e.peer
                self.peer:timeout(16, 2000, 6000)
                self.round = Round.new(self.outfit, guestOutfit)
                self.round:start(false)
                self.peer:send(offer)
            end
        end
    elseif self.peer and e.peer:index() == self.peer:index() then
        if e.type == 'disconnect' then
            self.peer = nil
            return self.view and 'coop_disconnected' or 'coop_connect_error'
        elseif e.type == 'receive' then
            if self.slot == 1 and #e.data <= 32 then
                local cmd, serial, aim = e.data:match('^([DBF]):(%d+):(%-?%d+)$')
                if cmd and tonumber(serial) == self.round.serial then
                    self.round:action(2, actions[cmd], tonumber(aim) / 100)
                end
            elseif self.slot == 2 then
                if e.data == offer then self.accepted = true
                elseif self.accepted and #e.data <= 4096 then
                    local v = protocol.decode(e.data)
                    if v then
                        if self.view and v.serial == self.view.serial then
                            for i, p in ipairs(v.miners) do
                                local old = self.view.miners[i]
                                if p.money > old.money then sounds.Money:play()
                                elseif p.blast and not old.blast then sounds.Explosive:play()
                                elseif p.moving and not old.moving then sounds.GrabStart:play() end
                            end
                        end
                        self.view = v
                    end
                end
            end
        end
    end
end

function Network:update(dt)
    self.clock = self.clock + dt
    self:discovery()
    if not self.transport then return end
    for i = 1, 32 do
        local e = self.transport:service(0)
        if not e then break end
        local failure = self:event(e)
        if failure then return failure end
    end
    if self.slot == 2 and not self.view and self.clock > 7 then return 'coop_connect_error' end
    if self.round then
        self.round:update(dt)
        local v = self.round:view()
        local changed = not self.view or v.serial ~= self.view.serial or v.phase ~= self.view.phase
        self.view = v
        if changed or v.phase == 0 then
            self.peer:send(protocol.encode(v), 0, changed and 'reliable' or 'unreliable')
            self.transport:flush()
        end
    end
end

return Network
