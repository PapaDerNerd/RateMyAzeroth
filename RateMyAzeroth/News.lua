-- Rate My Azeroth - Rezension des Tages und Meldungen über neue Daumen
local _, ns = ...
local L = ns.L

---------------------------------------------------------------- Rezension des Tages
local KEEP = 60 -- so viele frühere Tage merkt sich das Addon, damit sich nichts schnell wiederholt

local function DayNumber()
    -- Fortlaufende Tageszahl des Kalenders, unabhängig von der Zeitzone
    local d = date("*t")
    local a = math.floor((14 - d.month) / 12)
    local y, m = d.year + 4800 - a, d.month + 12 * a - 3
    return d.day + math.floor((153 * m + 2) / 5) + 365 * y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400)
end

local function Pick(day)
    local _, all = ns.TopByZone()
    local seen, jokes, best = {}, {}
    for _, rid in ipairs(ns.db.dailySeen) do seen[rid] = true end
    for _, e in ipairs(all) do
        if e.bundled then jokes[#jokes + 1] = e
        -- Echte Rezensionen nur, wenn sie jemandem gefallen haben. So landet kein Spam auf der Startseite.
        -- "all" ist nach Beliebtheit sortiert, die erste passende ist also die beste.
        elseif not best and not e.mine and e.up > e.down and not seen[e.rid] then best = e end
    end
    if best then return best end
    -- Sonst eine mitgelieferte: am selben Tag bei allen Spielern dieselbe, Wiederholung erst nach einem ganzen Durchlauf
    table.sort(jokes, function(a, b) return a.rid < b.rid end)
    return #jokes > 0 and jokes[(day * ns.DailyStep(#jokes)) % #jokes + 1] or nil
end

-- Schrittweite ohne gemeinsamen Teiler mit n, damit wirklich jede einmal drankommt
function ns.DailyStep(n)
    local function gcd(a, b) while b > 0 do a, b = b, a % b end return a end
    local s = math.max(1, math.floor(n * 0.38))
    while gcd(s, n) ~= 1 do s = s + 1 end
    return s
end

-- Bleibt den ganzen Tag gleich, außer sie wird gelöscht, ausgeblendet oder schlecht bewertet
function ns.Daily()
    local db, day = ns.db, DayNumber()
    if db.daily and db.daily.day == day then
        for _, e in ipairs(ns.List((strsplit("#", db.daily.rid)))) do
            if e.rid == db.daily.rid and not e.mine and (e.bundled or e.up >= e.down) then return e end
        end
    end
    local e = Pick(day)
    if not e then return nil end
    db.daily = { day = day, rid = e.rid }
    if not e.bundled then
        table.insert(db.dailySeen, e.rid)
        while #db.dailySeen > KEEP do table.remove(db.dailySeen, 1) end
    end
    return e
end

local function TellDaily()
    local day = DayNumber()
    if not ns.db.options.news or ns.db.dailyTold == day then return end
    local e = ns.Daily()
    if not e then return end
    ns.db.dailyTold = day
    ns.Print(L.DAILY_CHAT:format(ns.SubjectName(e.key, e.r), ns.Stars(e.s, 12), ns.Cut(ns.EntryText(e), 160), ns.EntryBy(e)))
end

---------------------------------------------------------------- Neue Daumen für die eigenen Rezensionen
-- ns.db.thumbs merkt sich je Ziel den höchsten schon gemeldeten Stand. Wer seinen Daumen
-- zurücknimmt und neu vergibt, löst deshalb keine zweite Meldung aus.
local waiting, lastTold

local function Ups(key, r) return (ns.Votes(key .. "#" .. ns.FullName(r.a))) end

local function TellThumbs()
    waiting = false
    local sum, most, name, count = 0, 0, nil, 0
    for key, r in pairs(ns.db.reviews) do
        local up = Ups(key, r)
        local new = up - (ns.db.thumbs[key] or 0)
        if new > 0 then
            ns.db.thumbs[key] = up
            sum, count = sum + new, count + 1
            if new > most then most, name = new, ns.SubjectName(key, r) end
        end
    end
    if sum == 0 or not ns.db.options.news then return end
    lastTold = GetTime()
    ns.Print(count > 1 and L.THUMB_ALL:format(sum, name) or sum == 1 and L.THUMB_ONE:format(name) or L.THUMB_MANY:format(name, sum))
end

-- Sammelt kurz und meldet höchstens alle fünf Minuten
function ns.ThumbNews()
    if waiting then return end
    waiting = true
    C_Timer.After(math.max(20, lastTold and lastTold + 300 - GetTime() or 0), TellThumbs)
end

function ns.NewsStart()
    local db = ns.db
    db.dailySeen = db.dailySeen or {}
    if not db.thumbs then
        -- Erster Start mit dieser Version: Bisheriges gilt als bekannt
        db.thumbs = {}
        for key, r in pairs(db.reviews) do db.thumbs[key] = Ups(key, r) end
    end
    C_Timer.After(6, TellDaily)
end
