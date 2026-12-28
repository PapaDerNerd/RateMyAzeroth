-- Rate My Azeroth - Austausch von Rezensionen und Daumen zwischen Spielern
--
-- Grundregeln:
-- * Jeder verschickt nur, was der gerade gespielte Charakter selbst geschrieben hat.
-- * Wem etwas gehört, bestimmt allein der Absendername vom Server, nie der Inhalt.
-- * Jede Rezension, jeder Daumen und jede Löschung trägt einen Stand (Revision).
--   Ältere Stände werden verworfen, die Reihenfolge der Nachrichten ist also egal.
-- * Die Hintergrundlast des Kanals bleibt etwa gleich, egal wie viele mitmachen:
--   je mehr aktive Nutzer, desto seltener meldet sich jeder einzelne.
local _, ns = ...
local Safe = ns.Safe
local PREFIX, CHANNEL = "RateMyAzeroth2", "RateMyAzeroth"
local MAX_LEN, SHARDS = 240, 3
local MAX_PER_KEY, MAX_OTHERS, MAX_VOTES, MAX_PARTIAL = 60, 3000, 20000, 50
local ENOUGH_REVIEWS, ENOUGH_VOTES = 15, 40
local TOMB_DAYS, MAX_TOMB = 30, 5000
-- Höchstens so viel nimmt das Addon von einem einzelnen Absender an
local PER_SENDER = { R = 500, V = 2000, D = 300 }

local S = { peers = 0, shard = 1, blocked = false, sent = 0, failed = 0, got = 0, reviews = 0, dropped = 0, logged = true, others = 0, votes = 0, tombs = 0 }
ns.sync = S

local queue, inQueue, inflight = {}, {}, nil   -- wichtige Sachen; gleiche Einträge werden zusammengefasst
local drip, dripAt = {}, 0                     -- Hintergrund
local partial, partials, active, lastSent, asked, flood, answers = {}, 0, {}, {}, {}, {}, {}
local msgId, second, secondCount, hellos = 0, 0, 0, 0
local fails, pausedUntil, cleanAt = 0, 0, 0
local helloTries = 0
local own = {} -- selbst verschickte Nachrichten, solange der eigene volle Name noch unbekannt ist
local owned = { R = {}, V = {}, D = {} } -- wie viel von welchem Absender gespeichert ist

local function Own(kind, sender, d) owned[kind][sender] = (owned[kind][sender] or 0) + d end
local function Full(kind, sender) return (owned[kind][sender] or 0) >= PER_SENDER[kind] end

local function On() return ns.db and ns.db.options.sync end
local function Mine(r) return r and r.a == ns.Char() end

-- Nutzer, die in den letzten 30 Minuten zu hören waren
local function Active()
    local n, now = 0, GetTime()
    for who, t in pairs(active) do if now - t > 1800 then active[who] = nil else n = n + 1 end end
    return n
end
local function Repeat() return Active() < 20 and 120 or 600 end

---------------------------------------------------------------- Nachrichten bauen (erst beim Senden, immer der neueste Stand)
local build = {}
function build.H() return "H^" .. ns.VERSION .. "^" .. (S.nonce or "0") end
function build.Q(key) return "Q^" .. key end
function build.R(key)
    local r = ns.db.reviews[key]
    if not Mine(r) then return end
    return table.concat({ "R", key, r.v, r.s, r.c, (r.p[1] or 1) .. "." .. (r.p[2] or 1) .. "." .. (r.p[3] or 1),
        r.r, r.z or 0, ns.Clean(r.n), r.x and ns.Filter(r.x) or "" }, "^"), true
end
function build.D(key)
    local g = ns.db.gone[key]
    return Mine(g) and ("D^" .. key .. "^" .. g.v) or nil
end
-- Admin-Entscheidungen; andere nehmen sie nur vom echten Admin-Charakter an
function build.M(id)
    local m = ns.db.mod[id]
    return ns.IsAdmin() and m and table.concat({ "M", id, m.v, m.s, m.t }, "^") or nil
end
-- Alle eigenen Daumen zu einem Ziel, höchstens 12 pro Nachricht, neueste zuerst
function build.V(key)
    local l, msgs = {}, {}
    for rid, v in pairs(ns.db.myvotes) do
        local k, author = strsplit("#", rid)
        if k == key and Mine(v) then l[#l + 1] = { author .. "~" .. v.v .. "~" .. v.t, v.t } end
    end
    table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    for i = 1, #l, 12 do
        local out = { "V", key }
        for j = i, math.min(i + 11, #l) do out[#out + 1] = l[j][1] end
        msgs[#msgs + 1] = table.concat(out, "^")
    end
    return msgs[1] and msgs or nil
end
-- Ein einzelner, gerade geänderter Daumen
function build.W(rid)
    local v = ns.db.myvotes[rid]
    local key, author = strsplit("#", rid)
    return Mine(v) and ("V^" .. key .. "^" .. author .. "~" .. v.v .. "~" .. v.t) or nil
end

local function Split(msg)
    if #msg <= MAX_LEN then return { msg } end
    local parts = {}
    while #msg > 0 do
        local n = math.min(MAX_LEN - 12, #msg)
        while n < #msg and msg:byte(n + 1) >= 128 and msg:byte(n + 1) < 192 do n = n - 1 end -- keinen Umlaut zerteilen
        parts[#parts + 1] = msg:sub(1, n)
        msg = msg:sub(n + 1)
    end
    msgId = msgId % 999 + 1
    for i, p in ipairs(parts) do parts[i] = ("#%d:%d:%d:"):format(msgId, i, #parts) .. p end
    return parts
end

---------------------------------------------------------------- Senden
local function Push(id, front)
    if not On() or inQueue[id] then return end
    inQueue[id] = true
    table.insert(queue, front and 1 or #queue + 1, id)
end

function ns.SendReview(key) Push("R" .. key) end
function ns.SendVote(rid) Push("W" .. rid) end
function ns.SendMod(id) Push("M" .. id, true) end
function ns.SendDelete(key) Push("D" .. key) end

function ns.Ask(key)
    if not On() or (asked[key] and GetTime() - asked[key] < 300) then return end
    asked[key] = GetTime()
    Push("Q" .. key)
end

local function ChannelId(shard)
    local id = Safe((GetChannelName(CHANNEL .. (shard or S.shard))))
    return id and id > 0 and id or nil
end

local function Routes()
    local id = not S.blocked and ChannelId()
    if id then return { { "CHANNEL", id } } end
    local r = {}
    if IsInGuild() then r[#r + 1] = { "GUILD" } end
    if IsInRaid() then r[#r + 1] = { "RAID" } elseif IsInGroup() then r[#r + 1] = { "PARTY" } end
    return r
end

-- Hintergrund: der Reihe nach eigene Sachen, neueste zuerst, danach von vorn
local function NextDrip()
    if #drip == 0 then
        local l, seen = {}, {}
        for key, r in pairs(ns.db.reviews) do if Mine(r) then l[#l + 1] = { "R" .. key, r.v } end end
        for key, g in pairs(ns.db.gone) do if Mine(g) then l[#l + 1] = { "D" .. key, g.v } end end
        for rid, v in pairs(ns.db.myvotes) do
            local id = "V" .. (strsplit("#", rid))
            if Mine(v) and not seen[id] then seen[id] = true; l[#l + 1] = { id, v.t } end
        end
        if ns.IsAdmin() then for id, m in pairs(ns.db.mod) do l[#l + 1] = { "M" .. id, m.t } end end
        table.sort(l, function(a, b) return a[2] < b[2] end)
        for i, e in ipairs(l) do drip[i] = e[1] end
    end
    return table.remove(drip)
end

local function DripPause() return math.max(30, Active() * 3) end

local function NextItem()
    -- Zuerst nur die Anmeldung, bis klar ist, unter welchem Namen uns andere sehen
    if not S.me and GetTime() - S.helloAt < 20 then
        if inQueue.H then
            for i, id in ipairs(queue) do if id == "H" then table.remove(queue, i) break end end
            inQueue.H = nil
            return "H"
        end
        return
    end
    if queue[1] then
        local id = table.remove(queue, 1)
        inQueue[id] = nil
        return id
    end
    if GetTime() >= dripAt then
        dripAt = GetTime() + DripPause() * (0.8 + math.random() * 0.4)
        local id = NextDrip()
        if id and not (lastSent[id] and GetTime() - lastSent[id] < Repeat()) then return id end
    end
end

-- Von Spielern geschriebener Text läuft über die protokollierte Variante,
-- damit Blizzard Meldungen dazu nachvollziehen kann.
local function SendRaw(msg, logged, route)
    local f = logged and S.logged and C_ChatInfo.SendAddonMessageLogged or C_ChatInfo.SendAddonMessage
    if logged and S.logged and C_ChatInfo.SendAddonMessageLogged and route[1] == "CHANNEL" and not S.loggedEcho then
        S.loggedAt = S.loggedAt or GetTime()
    end
    if not S.me then own[msg] = true end
    return Safe((f(PREFIX, msg, route[1], route[2])))
end

-- Merker aufräumen, die sonst eine lange Sitzung über wachsen würden
local function CleanUp(now)
    for who, f in pairs(flood) do if now - f.t > 60 then flood[who] = nil end end
    for key, t in pairs(asked) do if now - t > 300 then asked[key] = nil end end
    for id, t in pairs(lastSent) do if now - t > 600 then lastSent[id] = nil end end
end

local function Pump()
    if not On() or not S.helloAt then return end
    if GetTime() >= cleanAt then cleanAt = GetTime() + 120; CleanUp(GetTime()) end
    if GetTime() < pausedUntil then return end
    -- Kam die eigene Anmeldung nicht zurück? Dann nochmal, erst nach 15, später nach höchstens 120 Sekunden
    if S.nonce and lastSent.H and not inQueue.H and not inflight and GetTime() - lastSent.H > math.min(120, 15 * 2 ^ helloTries) then
        helloTries = helloTries + 1
        Push("H", true)
    end
    -- Kommt nur bei der protokollierten Variante kein Echo zurück, auf die normale umstellen
    if S.loggedAt and not S.loggedEcho and S.echo and S.logged and GetTime() - S.loggedAt > 15 then
        S.logged = false
        for id in pairs(lastSent) do if id:sub(1, 1) == "R" then lastSent[id] = nil; Push(id) end end
    end
    if C_ChatInfo.InChatMessagingLockdown and Safe((C_ChatInfo.InChatMessagingLockdown())) then return end
    local routes = Routes()
    if #routes == 0 then return end
    if not inflight then
        local id = NextItem()
        if not id then return end
        local msg, logged = build[id:sub(1, 1)](id:sub(2))
        if not msg then return end
        local parts = {}
        for _, m in ipairs(type(msg) == "table" and msg or { msg }) do
            for _, p in ipairs(Split(m)) do parts[#parts + 1] = p end
        end
        inflight = { id = id, parts = parts, n = 1, logged = logged }
    end
    -- Geteilte Nachrichten gehen immer am Stück raus
    for i = inflight.route or 1, #routes do
        local res = SendRaw(inflight.parts[inflight.n], inflight.logged, routes[i])
        S.result = res
        if res == 3 or res == 8 or res == 11 then inflight.route = i return end -- gedrosselt/gesperrt: gleich nochmal
        if res ~= false and (type(res) ~= "number" or res == 0) then inflight.ok = true end
    end
    if not inflight.ok then
        -- Echter Fehler: gilt nicht als verschickt. Später nochmal, mit wachsender Pause;
        -- nach drei Versuchen am Stück übernimmt der normale Hintergrundversand.
        S.failed, S.failCode = S.failed + 1, S.result
        fails = fails + 1
        pausedUntil = GetTime() + math.min(120, 5 * fails)
        if inflight.id == "H" or fails < 3 then Push(inflight.id, true) end
        inflight = nil
        return
    end
    fails = 0
    S.sent = S.sent + 1
    inflight.ok = nil
    inflight.route = nil
    inflight.n = inflight.n + 1
    if inflight.n > #inflight.parts then
        lastSent[inflight.id] = GetTime() -- erst jetzt gilt es als verschickt
        inflight = nil
    end
end

---------------------------------------------------------------- Prüfen und Speichern
local function Int(s, lo, hi)
    local n = tonumber(s)
    return n and n % 1 == 0 and n >= lo and n <= hi and n or nil
end
local function Key(k) return k and k:match("^[NZ]:%d%d?%d?%d?%d?%d?%d?$") end
local function Rev(v) return Int(v, 1, ns.Now() + 86400) end

-- Daumen und Stand in einer Zahl
local function Pack(v, rev) return rev * 4 + v + 1 end
function ns.VoteValue(n) return n % 4 - 1 end

-- Hält die Datenbank auch während einer langen Sitzung klein
function ns.Prune()
    local db, now = ns.db, ns.Now()
    local all, n = {}, 0
    for key, list in pairs(db.others) do for who, r in pairs(list) do all[#all + 1] = { key, who, r.v } end end
    if #all > MAX_OTHERS then
        table.sort(all, function(a, b) return a[3] > b[3] end)
        for i = #all, math.floor(MAX_OTHERS * 0.9) + 1, -1 do
            local e = table.remove(all)
            db.others[e[1]][e[2]] = nil
            if not next(db.others[e[1]]) then db.others[e[1]] = nil end
        end
    end
    S.others = #all
    local tombs = {}
    for id, v in pairs(db.tomb) do
        if now - v > TOMB_DAYS * 86400 then db.tomb[id] = nil else tombs[#tombs + 1] = { id, v } end
    end
    if #tombs > MAX_TOMB then
        table.sort(tombs, function(a, b) return a[2] > b[2] end)
        for i = #tombs, math.floor(MAX_TOMB * 0.9) + 1, -1 do db.tomb[tombs[i][1]] = nil; tombs[i] = nil end
    end
    S.tombs = #tombs
    for key, g in pairs(db.gone) do if now - g.v > TOMB_DAYS * 86400 then db.gone[key] = nil end end
    for _, l in pairs(db.votes) do for _ in pairs(l) do n = n + 1 end end
    if n > MAX_VOTES then
        local v = {}
        for rid, l in pairs(db.votes) do for who, p in pairs(l) do v[#v + 1] = { rid, who, p } end end
        table.sort(v, function(a, b) return a[3] < b[3] end)
        for i = 1, n - math.floor(MAX_VOTES * 0.9) do
            db.votes[v[i][1]][v[i][2]] = nil
            if not next(db.votes[v[i][1]]) then db.votes[v[i][1]] = nil end
        end
        n = math.floor(MAX_VOTES * 0.9)
    end
    S.votes = n
    -- Anteile der einzelnen Absender neu zählen
    owned.R, owned.V, owned.D = {}, {}, {}
    for _, list in pairs(db.others) do for who in pairs(list) do Own("R", who, 1) end end
    for _, l in pairs(db.votes) do for who in pairs(l) do Own("V", who, 1) end end
    for id in pairs(db.tomb) do Own("D", (id:match("#(.*)$")) or "", 1) end
end

---------------------------------------------------------------- Empfangen
local handle = {}
-- Neuer Nutzer: der Admin schickt die neuesten Entscheidungen, falls nicht eben erst geschehen
local function Fresh(id) return lastSent[id] and GetTime() - lastSent[id] < Repeat() end
local function PushMods(match)
    if not ns.IsAdmin() then return end
    local l, pause = {}, math.min(600, math.max(30, Active()))
    for id, m in pairs(ns.db.mod) do if (not match or id:find(match, 1, true)) and not (lastSent["M" .. id] and GetTime() - lastSent["M" .. id] < pause) then l[#l + 1] = { id, m.t, id:sub(1, 1) == "A" and m.s == 1 } end end
    -- Gesperrte Verfasser zuerst, dann die neuesten
    table.sort(l, function(a, b) if a[3] ~= b[3] then return a[3] end return a[2] > b[2] end)
    for i = 1, math.min(10, #l) do Push("M" .. l[i][1]) end
end
-- Bei wenigen Nutzern grüßen die Anwesenden zurück, sonst wüsste der Neue nichts von ihnen.
-- Höchstens einmal pro Minute; kam die eigene Anmeldung eben erst, wird der Gruß nachgeholt.
local GREET_MAX = 20
local greeting
function handle.H()
    C_Timer.After(2 + math.random() * 8, function() PushMods() end)
    if greeting or not S.newcomer or Active() >= GREET_MAX then return end
    greeting = true
    local rest = lastSent.H and lastSent.H + 60 - GetTime() or 0
    C_Timer.After(math.max(2, rest) + math.random() * 8, function()
        greeting = false
        if S.me and not S.nonce then Push("H") end
    end)
end

function handle.M(sender, id, v, s, t)
    if not ns.IsAdminName(sender) then return end
    v, s, t = Int(v, 0, ns.Now() + 86400), Int(s, 0, 1), Rev(t)
    if not (v and s and t and id) then return end
    local kind, a, b = strsplit("~", id)
    if kind == "R" then if not Key(a) or not b or b == "" then return end
    elseif kind ~= "A" or not a or a == "" then return end
    local old = ns.db.mod[id]
    if old and old.t >= t then return end
    ns.db.mod[id] = { v = v, s = s, t = t }
    return true
end

-- Jemand fragt nach einem Ziel: mit Zufallspause antworten, außer es haben schon genug geantwortet
function handle.Q(_, key)
    key = Key(key)
    if not key then return end
    asked[key] = GetTime() -- die Antworten hören alle mit
    if answers[key] then return end -- zu diesem Ziel läuft schon eine Antwort
    local a = { R = 0, V = 0, seen = {} }
    answers[key] = a
    C_Timer.After(1 + math.random() * math.min(20, 4 + Active() * 0.1), function()
        answers[key] = nil
        PushMods("~" .. key .. "~")
        if ns.db.gone[key] and not Fresh("D" .. key) then Push("D" .. key) end
        if ns.db.reviews[key] and a.R < ENOUGH_REVIEWS and not Fresh("R" .. key) then Push("R" .. key) end
        if a.V < ENOUGH_VOTES and not Fresh("V" .. key) and build.V(key) then Push("V" .. key) end
    end)
end

-- Jeder Absender zählt je Nachfrage nur einmal
local function Count(key, kind, sender)
    local a = answers[key]
    if a and not a.seen[kind .. sender] then a.seen[kind .. sender] = true; a[kind] = a[kind] + 1 end
end

function handle.R(sender, key, v, s, c, p, r, z, n, x)
    key, v, s, r, z = Key(key), Rev(v), Int(s, 1, 5), Int(r, 1, 1000), Int(z, 0, 9999999)
    if not (key and v and s and r and z and ns.PHRASES[c]) then return end
    if (c == "zone") ~= (key:sub(1, 1) == "Z") then return end
    local a, b, d = (p or ""):match("^(%d%d?)%.(%d%d?)%.(%d%d?)$")
    if not a then return end
    n = ns.Cut(ns.Filter(n), 60)
    if n == "" then return end
    x = ns.Cut(ns.Filter(x), 400)
    p = { tonumber(a), tonumber(b), tonumber(d) }
    -- Unbekannte Bausteine (neuere Version) sind erlaubt, ganz ohne lesbaren Text aber nicht
    if x == "" and ns.Compose(c, p) == "" then return end
    if (ns.db.tomb[key .. "#" .. sender] or 0) >= v then return end
    local list = ns.db.others[key] or {}
    if list[sender] then
        if list[sender].v == v then Count(key, "R", sender) end
        if list[sender].v >= v then return end
    else
        if Full("R", sender) then return end
        local count, oldest = 0, nil
        for who, e in pairs(list) do
            count = count + 1
            if not oldest or e.v < list[oldest].v then oldest = who end
        end
        if count >= MAX_PER_KEY then
            if list[oldest].v >= v then return end
            list[oldest] = nil
            Own("R", oldest, -1)
            S.others = S.others - 1
        end
        Own("R", sender, 1)
        S.others = S.others + 1
    end
    Count(key, "R", sender)
    S.reviews = S.reviews + 1
    list[sender] = { v = v, t = v, s = s, c = c, p = p, r = r, z = z > 0 and z or nil,
        n = n, x = x ~= "" and x or nil, a = sender }
    ns.db.others[key] = list
    if S.others > MAX_OTHERS then ns.Prune() end
    return true
end

function handle.V(sender, key, ...)
    key = Key(key)
    if not key then return end
    Count(key, "V", sender)
    local changed
    for i = 1, math.min(12, select("#", ...)) do
        local author, v, rev = strsplit("~", (select(i, ...)))
        v, rev = Int(v, -1, 1), Rev(rev)
        if v and rev and author ~= sender and #author > 1 and #author <= 60 and not author:find("#", 1, true) then
            local rid = key .. "#" .. author
            local l = ns.db.votes[rid] or {}
            local new = Pack(v, rev)
            if l[sender] and math.floor(l[sender] / 4) < rev or not l[sender] and not Full("V", sender) then
                if ns.db.reviews[key] then ns.ThumbNews() end
                if not l[sender] then S.votes = S.votes + 1; Own("V", sender, 1) end
                l[sender] = new
                ns.db.votes[rid] = l
                changed = true
            end
        end
    end
    if S.votes > MAX_VOTES then ns.Prune() end
    return changed
end

function handle.D(sender, key, v)
    key, v = Key(key), Rev(v)
    if not (key and v) then return end
    local id = key .. "#" .. sender
    if (ns.db.tomb[id] or 0) >= v then return end
    local list = ns.db.others[key]
    if list and list[sender] and list[sender].v > v then return end
    local known = list and list[sender]
    if not ns.db.tomb[id] then
        if not known and Full("D", sender) then return end
        Own("D", sender, 1)
        S.tombs = S.tombs + 1
    end
    ns.db.tomb[id] = v
    if known then
        list[sender] = nil
        Own("R", sender, -1)
        S.others = S.others - 1
        if not next(list) then ns.db.others[key] = nil end
    end
    if S.tombs > MAX_TOMB then ns.Prune() end
    return known ~= nil
end

local function Drop() S.dropped = S.dropped + 1 end

local function Assemble(sender, msg)
    local id, i, n, chunk = msg:match("^#(%d+):(%d+):(%d+):(.*)$")
    if not id then return msg:sub(1, 1) ~= "#" and msg or nil end
    i, n = tonumber(i), tonumber(n)
    if n < 2 or n > 4 or i > n or i < 1 then return end
    local now, slot = GetTime(), sender .. "#" .. id
    local p = partial[slot]
    if not p or p.n ~= n then
        if not p then
            if partials >= MAX_PARTIAL then
                for k, e in pairs(partial) do if now - e.t > 30 then partial[k] = nil; partials = partials - 1; Drop() end end
                if partials >= MAX_PARTIAL then return end
            end
            partials = partials + 1
        end
        p = { n = n }
        partial[slot] = p
    end
    if p.t and now - p.t > 30 then for k = 1, n do p[k] = nil end end
    p.t, p[i] = now, chunk
    for k = 1, n do if not p[k] then return end end
    partial[slot] = nil
    partials = partials - 1
    return table.concat(p, "", 1, n)
end

local function Receive(event, prefix, msg, dist, sender)
    prefix, msg, dist, sender = Safe(prefix), Safe(msg), Safe(dist), Safe(sender)
    if prefix ~= PREFIX or type(msg) ~= "string" or type(sender) ~= "string" or not On() then return end
    sender = ns.Clean(Ambiguate(sender, "none"))
    if sender == "" or #sender > 60 or sender:find("[#~]") then return end
    -- Eigenes Echo an der Zufallszahl der Anmeldung erkennen; daraus folgt der volle Name
    if S.nonce and msg:match("^H%^[^%^]*%^(%d+)$") == S.nonce then
        S.nonce = nil -- gilt nur einmal, sonst könnte sie jemand wiederholen
        S.me = sender
        wipe(own)
        ns.db.full[ns.Char()] = sender
    end
    -- Solange der volle Name unbekannt ist, darf das eigene Echo nicht als fremder Spieler zählen
    if not S.me and own[msg] then return end
    if sender == S.me then
        if dist == "CHANNEL" then S.echo = true end
        if event == "CHAT_MSG_ADDON_LOGGED" then S.loggedEcho = true end
        return
    end
    if ns.db.blocked[sender] then return end
    -- Schutz vor Überflutung: pro Absender und insgesamt
    local now = GetTime()
    local f = flood[sender]
    if not f or now - f.t > 60 then f = { t = now, n = 0 }; flood[sender] = f end
    f.n = f.n + 1
    if f.n > 60 then return Drop() end -- verbraucht nichts vom gemeinsamen Kontingent
    if now - second >= 1 then second, secondCount, hellos = now, 0, 0 end
    local first = msg:sub(1, 2)
    if first == "H^" then
        hellos = hellos + 1
        if hellos > 20 then -- viele Anmeldungen dürfen den Rest nicht verdrängen: nur mitzählen
            if not active[sender] then S.peers = S.peers + 1 end
            active[sender] = now
            return
        end
    end
    secondCount = secondCount + 1
    -- Kleine Reserve für Admin-Entscheidungen und Löschungen
    local reserve = first == "D^" or (first == "M^" and ns.IsAdminName(sender))
    if secondCount > (reserve and 80 or 60) then return Drop() end
    S.got, S.lastGot, S.lastFrom = S.got + 1, now, sender
    S.newcomer = not active[sender]
    if S.newcomer then S.peers = S.peers + 1 end
    active[sender] = now
    msg = Assemble(sender, msg)
    if not msg then return end
    local a = { strsplit("^", msg) }
    local h = handle[a[1]]
    if not h then return Drop() end
    if h(sender, unpack(a, 2)) then ns.QueueRefresh() end
end

---------------------------------------------------------------- Kanal
local function Hello()
    S.nonce = tostring(math.random(100000000, 999999999))
    S.helloAt = GetTime()
    S.me = S.me or ns.db.full[ns.Char()] -- vom letzten Mal bekannt, die Anmeldung bestätigt ihn
    helloTries, lastSent.H = 0, nil
    dripAt = GetTime() + 25 + math.random() * 20
    Push("H", true)
end

local function Join()
    if not On() or S.blocked then return end
    -- Nach einem /reload ist man oft noch drin: dann einfach weitermachen
    for i = 1, SHARDS do if ChannelId(i) then S.shard = i return Hello() end end
    JoinTemporaryChannel(CHANNEL .. S.shard)
    C_Timer.After(5, function()
        if ChannelId() then return Hello() end
        if S.shard < SHARDS then
            S.shard = S.shard + 1 -- voll oder nicht verfügbar: nächsten versuchen
            return Join()
        end
        S.blocked = true
        Hello()
    end)
end

function ns.SyncStart()
    if S.started or not On() then return end
    S.started = true
    ns.Prune()
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    local f = CreateFrame("Frame")
    f:RegisterEvent("CHAT_MSG_ADDON")
    f:RegisterEvent("CHAT_MSG_ADDON_LOGGED")
    f:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
    f:SetScript("OnEvent", function(_, event, ...)
        if event ~= "CHAT_MSG_CHANNEL_NOTICE" then return Receive(event, ...) end
        local what, a, b = Safe((...)), Safe((select(4, ...))), Safe((select(9, ...)))
        local ours = (type(a) == "string" and a:find(CHANNEL, 1, true)) or (type(b) == "string" and b:find(CHANNEL, 1, true))
        if what == "NOT_ALLOWED_IN_CHANNEL" and ours and not S.blocked then
            S.blocked, S.echo, inflight = true, false, nil
            wipe(lastSent)
            Hello()
        end
    end)
    C_Timer.NewTicker(1.3, Pump)
    -- Erst nach den Standardkanälen beitreten, sonst verschieben sich /1 und /2
    -- und nicht alle im selben Moment
    C_Timer.After(12 + math.random() * 12, Join)
end

-- Statuszeile im Fenster
function ns.StatusLine()
    local L, n = ns.L, Active()
    if not On() then return "|cff888888" .. L.ST_OFF .. "|r" end
    local reviews = S.others == 1 and L.ST_REV_ONE or S.others > 0 and L.ST_REV:format(S.others)
    local tail = reviews and "  -  " .. reviews or ""
    if n > 0 then return "|cff40d040" .. (n == 1 and L.ST_ONE or L.ST_MANY:format(n)) .. "|r" .. tail end
    if S.blocked and #Routes() == 0 then return "|cffd08040" .. L.ST_NONE .. "|r" end
    if not S.echo and not S.blocked then return "|cff888888" .. (S.helloAt and GetTime() - S.helloAt > 45 and L.ST_RETRY or L.ST_WAIT) .. "|r" .. tail end
    return "|cffb0a890" .. (reviews and L.ST_QUIET or L.ST_ALONE) .. "|r" .. tail
end

function ns.SyncStatus()
    local L = ns.L
    if not On() then return L.SYNC_OFF end
    local how
    if S.blocked then how = #Routes() > 0 and L.SYNC_GROUP or L.SYNC_NONE
    elseif S.peers > 0 then how = L.SYNC_CHANNEL
    elseif S.echo then how = L.SYNC_ECHO
    else how = L.SYNC_WAIT end
    return how .. "  " .. L.SYNC_PEERS:format(Active())
end

-- Für /rma debug: { Bezeichnung, Wert }
function ns.SyncDebug()
    local function YN(v) return v and "|cff40ff40ja / yes|r" or "|cffff6060nein / no|r" end
    return {
        { "Version", ns.VERSION },
        { "Austausch / Exchange", On() and "an / on" or "aus / off" },
        { "Kanal / Channel", CHANNEL .. S.shard .. "  (" .. tostring(ChannelId() or "-") .. ")" },
        { "Kanal gesperrt / blocked", S.blocked and "|cffff6060ja / yes|r" or "nein / no" },
        { "Eigenes Echo / own echo", YN(S.echo) .. (helloTries > 0 and "  (" .. helloTries + 1 .. "x)" or "") },
        { "Von anderen gehört / heard others", YN(S.got > 0) },
        { "Mein Name / my name", S.me or "?" },
        { "Region", ns.RegionDebug() },
        { "Admin", ns.IsAdmin() and "|cff40ff40ja / yes|r" or "nein / no" },
        { "Protokolliert / logged", (S.logged and "an / on" or "aus / off") .. (S.loggedEcho and ", Echo ok" or "") },
        { "Aktive Nutzer / active users", Active() },
        { "Gesendet / sent", S.sent },
        { "Fehlgeschlagen / failed", S.failed .. (S.failCode ~= nil and "  (Code " .. tostring(S.failCode) .. ")" or "") },
        { "Letzter Code / last result", tostring(S.result == nil and "-" or S.result) },
        { "Empfangen / received", S.got },
        { "Davon Rezensionen / reviews", S.reviews },
        { "Verworfen / dropped", S.dropped },
        { "Warteschlange / queue", #queue + (inflight and 1 or 0) },
        { "Fremde Rezensionen / reviews", S.others },
        { "Fremde Daumen / votes", S.votes },
        { "Letzter Tod / last death", ns.db.lastDeath or "-" },
        { "Zuletzt gehört / last heard", S.lastGot and (S.lastFrom .. ", " .. math.floor(GetTime() - S.lastGot) .. " s") or "-" },
    }
end
