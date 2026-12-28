-- Rate My Azeroth - Moderation: Admins, Sperrliste, Meldungen
--
-- Admin-Befehle nimmt das Addon nur an, wenn der SERVER genau diesen Absender meldet.
-- Den Namen hier zu ändern bringt also nichts: andere Spieler hören trotzdem nicht darauf.
local _, ns = ...
local Safe = ns.Safe

local EUROPE = 3
ns.ADMINS = { ["pleasehold theline"] = EUROPE } -- klein geschrieben = Region

-- Sperrliste, die mit jedem Update mitkommt. Schlüssel wie im Meldecode:
-- Rezension: ["F3~N:448~Vorname Nachname"] = { v = Stand, t = Zeitpunkt }
-- Verfasser: ["F3~Vorname Nachname"] = Zeitpunkt der Sperre
-- Der Zeitpunkt steht am Ende jedes Eintrags beim Kopieren der Sperrliste. Gibt es dazu auch eine
-- gespeicherte Admin-Entscheidung, gilt die neuere von beiden.
ns.BANNED_REVIEWS = {}
ns.BANNED_AUTHORS = {}

-- GetCurrentRegion() liefert in Forever nicht immer 1 bis 5, deshalb mehrere Wege:
-- Portal-Einstellung, dann Servername (z. B. "CAMWOWEU..."), dann die Nummer.
local REGIONS = { US = 1, KR = 2, EU = 3, TW = 4, CN = 5 }
local function Ask(f, ...)
    if not f then return nil end
    local ok, v = pcall(f, ...)
    return ok and Safe(v) or nil
end
local function Raw()
    return Ask(C_CVar and C_CVar.GetCVar or GetCVar, "portal"), Ask(GetRealmName), Ask(GetCurrentRegion)
end
local function Region()
    local portal, realm, number = Raw()
    local id = type(portal) == "string" and REGIONS[portal:upper()]
    if not id and type(realm) == "string" then id = REGIONS[realm:upper():match("WOW(%u%u)") or ""] end
    if not id and type(number) == "number" and number >= 1 and number <= 5 then id = number end
    return id or 0
end
function ns.RegionDebug()
    local portal, realm, number = Raw()
    return Region() .. "  (" .. tostring(portal or "-") .. " / " .. tostring(realm or "-") .. " / " .. tostring(number or "-") .. ")"
end

local function Norm(name) return (ns.Clean(name):lower()) end
-- F = Forever, dazu die Region, weil Namen nur innerhalb einer Region eindeutig sind
function ns.World() return "F" .. Region() end

function ns.IsAdminName(name)
    return type(name) == "string" and ns.ADMINS[Norm(name)] ~= nil and ns.ADMINS[Norm(name)] == Region()
end
function ns.IsAdmin() return ns.IsAdminName(ns.sync.me or ns.FullName(ns.Char())) end

function ns.AuthorBanned(author)
    local m = ns.db.mod["A~" .. author]
    local banned = ns.BANNED_AUTHORS[ns.World() .. "~" .. author]
    if m and (not banned or m.t >= banned) then return m.s == 1 end
    return banned ~= nil
end

-- Vom Admin entfernt? Eine später geänderte Fassung (höherer Stand) zählt als neu.
function ns.ReviewRemoved(key, author, rev)
    if ns.AuthorBanned(author) then return true end
    local m = ns.db.mod["R~" .. key .. "~" .. author]
    local banned = ns.BANNED_REVIEWS[ns.World() .. "~" .. key .. "~" .. author]
    if m and (not banned or m.t >= banned.t) then return m.s == 1 and rev <= m.v end
    return banned ~= nil and rev <= banned.v
end

-- Alles, was eine fremde Rezension unsichtbar macht (außer Daumen)
function ns.IsHidden(key, author, r)
    return ns.db.blocked[author] ~= nil
        or (ns.db.reported[key .. "#" .. author] or 0) >= r.v
        or ns.ReviewRemoved(key, author, r.v)
end

-- Nur für den Admin: id = "R~Schlüssel~Verfasser" oder "A~Verfasser"
function ns.Moderate(id, state, rev, label)
    if not ns.IsAdmin() then return end
    local old = ns.db.mod[id]
    ns.db.mod[id] = { s = state, v = rev or old and old.v or 0, t = math.max(ns.Now(), (old and old.t or 0) + 1), n = label or old and old.n }
    ns.dirty = true
    ns.SendMod(id)
end

---------------------------------------------------------------- Meldung als Link zum Formular
local FORM = "https://docs.google.com/forms/d/e/1FAIpQLSfgxRCpBEVmxcPpHJe-r6kzEo9gHC4KJRy52zrRlCHHCnYdEA/viewform?usp=pp_url"
-- Müssen genau so heißen wie die Antworten im Formular
ns.REASONS = {
    { de = "Beleidigung oder Hass", en = "Insult or hate" },
    { de = "Spam oder Werbung", en = "Spam or advertising" },
    { de = "Private Daten", en = "Private information" },
    { de = "Sonstiges", en = "Other" },
}

local function Encode(s)
    return (s:gsub("[^%w%-_%.~]", function(c) return ("%%%02X"):format(c:byte()) end))
end

-- Fehlermeldung auf GitHub. Ohne Charakternamen, denn dort ist alles öffentlich.
function ns.BugLink()
    local build, _, _, toc = GetBuildInfo()
    local body = "What happened? / Was ist passiert?\n\n\nWhat did you do before? / Was hast du davor gemacht?\n\n\n---\nAddon " .. ns.VERSION
        .. ", WoW " .. tostring(build) .. " (" .. tostring(toc) .. "), " .. GetLocale()
        .. "\nChannel " .. (ns.sync.blocked and "blocked" or "ok") .. ", echo " .. (ns.sync.echo and "yes" or "no") .. ", received " .. ns.sync.got
    return "https://github.com/PapaDerNerd/RateMyAzeroth/issues/new?body=" .. Encode(body)
end

function ns.ReportCode(e) return ns.World() .. "~" .. e.key .. "~" .. e.uid .. "~" .. e.r.v end

function ns.ReportLink(e, reason)
    local r = ns.REASONS[reason]
    return FORM .. "&entry.1156986128=" .. Encode(r.de .. " / " .. r.en)
        .. "&entry.1741544153=" .. Encode(ns.ReportCode(e))
        .. "&entry.1003209391=" .. Encode(e.s .. "/5 " .. ns.EntryText(e))
end
