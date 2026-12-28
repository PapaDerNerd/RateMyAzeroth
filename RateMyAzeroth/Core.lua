-- Rate My Azeroth - Grundlagen: Sprache, Datenbank, Hilfsfunktionen
local ADDON, ns = ...

ns.VERSION = "0.6.1"
ns.MEDIA = "Interface\\AddOns\\RateMyAzeroth\\Media\\"

local de = {
    TOP = "Top", ALL_ZONES = "Ganz Azeroth", ZONE = "Gebiet: %s", PICK_ZONE = "Wähle ein Gebiet:", OTHER_ZONE = "Ohne Gebiet",
    NO_TOP = "Hier hat noch niemand etwas bewertet.", BY = "von %s", MORE = "Mehr ...", HIDE_PLAYER = "Diesen Spieler ausblenden",
    CARD = "Als Bildkarte zeigen", REPORT = "Melden", REPORT_WHY = "Warum möchtest du diese Rezension melden?",
    REPORT_COPY = "Link kopieren und absenden", REPORT_HOW = "Drücke Strg+C, füge den Link in deinen Browser ein und klicke dort auf Senden. Du brauchst kein Konto. Dabei gehen der Name des Verfassers und sein Text an Google Forms.",
    REPORT_KEYS = "Drücke Strg+C zum Kopieren.", REPORT_DONE = "Fertig, Rezension ausblenden", REPORT_THANKS = "Danke! Diese Rezension siehst du jetzt nicht mehr.",
    REMOVED = "Vom Admin entfernt", SLOGAN_foe = "Du bist gestorben. Jetzt hinterlasse eine Rezension.", SLOGAN_npc = "Azeroth hat jetzt Kundenservice. Leider.", SLOGAN_zone = "Schöne Gegend. Zu viele Wölfe.",
    SCREENSHOT = "Screenshot", CLOSE = "Schließen", HIDE_NAME = "Name verbergen", SHOW_NAME = "Name zeigen",
    MODEL_HINT = "Mausrad: Zoom, ziehen: drehen", BUG = "Fehler melden (GitHub)", BUG_HOW = "Drücke Strg+C und füge den Link in deinen Browser ein. Für GitHub brauchst du ein Konto.",
    SHOT_DONE = "Screenshot gespeichert (Ordner Screenshots).", SHOT_MANUAL = "Bitte mit der Druck-Taste aufnehmen.",
    ADMIN_REMOVE = "Admin: Für alle entfernen", ADMIN_BAN = "Admin: Verfasser für alle sperren", ADMIN_SURE = "%s wirklich für alle sperren?",
    ADMIN_DONE = "Erledigt und verschickt. Rückgängig: /rma admin", ADMIN_ONLY = "Das kann nur der Admin.",
    ADMIN_TITLE = "Moderation", ADMIN_EMPTY = "Noch nichts entfernt oder gesperrt.", ADMIN_HINT = "Anklicken macht rückgängig oder entfernt erneut.",
    ADMIN_EXPORT = "Sperrliste für das nächste Update kopieren", ADMIN_BANNED = "Gesperrt: %s", ADMIN_REMOVED = "Entfernt: %s, von %s", ADMIN_FREE = "Freigegeben,",
    HIDDEN = "%s wird ausgeblendet. Rückgängig in den Optionen.", UNHIDE = "Ausgeblendete Spieler wieder anzeigen (%d)",
    SCROLL = "%d bis %d von %d, weiter mit dem Mausrad", THUMBS = "%d Daumen hoch erhalten",
    OPT_SYNC = "Rezensionen und Daumen mit anderen Spielern austauschen",
    SYNC_OFF = "Austausch: aus.", SYNC_CHANNEL = "Austausch: aktiv.", SYNC_ECHO = "Austausch: Kanal offen, noch niemand gehört.", SYNC_GROUP = "Austausch: nur Gilde und Gruppe.",
    SYNC_NONE = "Austausch: Kanal gesperrt, keine Gilde oder Gruppe.", SYNC_WAIT = "Austausch: verbindet ...",
    SYNC_PEERS = "Aktive Nutzer: %d", SYNC_INFO = "Beim Austausch sehen andere deinen Charakternamen, deine Rezensionen und deine Daumen.",
    SYNC_FIRST = "Neu: Rezensionen und Daumen werden mit anderen Spielern geteilt, zusammen mit deinem Charakternamen. Abschalten: /rma, Optionen.",
    REVIEW = "Rezensionen", MINE = "Meine", OPTIONS = "Optionen",
    WRITE = "Rezension schreiben", EDIT = "Rezension bearbeiten",
    PUBLISH = "Veröffentlichen", CANCEL = "Abbrechen", RANDOM = "Zufall",
    MODE_PHRASES = "Textbausteine", MODE_FREE = "Eigener Text", FREE_HINT = "Schreib deine Rezension ...",
    SHARE = "In den Chat", DELETE = "Löschen", RATE_ZONE = "Dieses Gebiet bewerten",
    RATE = "Bewerten", CHANGE = "Ändern",
    NO_TARGET = "Nimm einen NPC oder Gegner ins Ziel\noder bewerte das Gebiet, in dem du bist.",
    NO_REVIEWS = "Noch keine Rezensionen.\nSei der Erste!",
    NO_MINE = "Du hast noch nichts bewertet.\nHogger wartet.",
    ONE = "%d Rezension", MANY = "%d Rezensionen", JOKE_ONE = "%d Spaß-Rezension", JOKE_MANY = "%d Spaß-Rezensionen", JOKE = "Spaß-Rezension",
    PICK_STARS = "Klicke auf die Sterne:",
    SLOT1 = "Eindruck", SLOT2 = "Erlebnis", SLOT3 = "Fazit",
    OWNER = "Antwort vom Inhaber", YOU = "Du", PREVIEW = "Vorschau",
    DEATH_1 = "Wie war dein Besuch bei\n%s?", DEATH_2 = "Schon wieder hier? Wie war es diesmal bei\n%s?",
    DEATH_3 = "Aller guten Dinge sind drei! Kundenkarte für\n%s?", DEATH_5 = "Du gehörst jetzt zu den Stammgästen von\n%s!",
    DEATH_10 = "Danke für deine langjährige Treue zu\n%s!", DEATH_N = "Besuch Nummer %d bei\n%s. Wie war es?",
    DEATH_TEST = "Nimm einen NPC oder Gegner ins Ziel und gib /rma tod noch einmal ein.", LATER = "Später",
    OPT_TOOLTIP = "Sterne im Tooltip anzeigen",
    OPT_BUTTON = "Bewerten-Knopf beim Anvisieren anzeigen",
    OPT_DEATH = "Nach einem Tod nach einer Bewertung fragen",
    OPT_NPC = "Mitgelieferte Spaß-Rezensionen anzeigen",
    HINT = "Den Bewerten-Knopf verschiebst du mit gedrückter rechter Maustaste.\nBefehle: /rma  -  /rma zone  -  /rma reset  -  /rma debug",
    LEVEL = "Ortskundiger Stufe %d: %s", NEXT = "Noch %d bis zur nächsten Stufe", MAXED = "Höchste Stufe erreicht",
    LEVELS = { "Tourist", "Gelegenheitsnörgler", "Stammgast", "Restaurantkritiker", "Schrecken der Gastwirte", "Sternemacher von Azeroth" },
    LEVELUP = "Neue Stufe: %s!",
    CHAT = "%s: %d von 5 Sternen. %s", NOT_NPC = "Spieler und Begleiter kann man nicht bewerten.",
    RESET = "Fensterpositionen zurückgesetzt.", ALT_NOTE = "Diese Rezension gehört deinem Charakter %s. Andere sehen die Änderung erst, wenn du wieder mit ihm spielst.",
    DAILY = "Rezension des Tages", DAILY_CHAT = "Rezension des Tages: %s %s \"%s\" (von %s). Ansehen: /rma",
    THUMB_ONE = "Deine Rezension über %s hat einen neuen Daumen hoch bekommen!", THUMB_MANY = "Deine Rezension über %s hat %d neue Daumen hoch bekommen!",
    THUMB_ALL = "Deine Rezensionen haben %d neue Daumen hoch bekommen, die meisten für %s!",
    OPT_NEWS = "Rezension des Tages und neue Daumen im Chat melden",
    ST_OFF = "Austausch ist aus. Einschalten: Optionen", ST_WAIT = "Austausch: verbindet ...", ST_RETRY = "Der Kanal antwortet nicht. Neuer Versuch läuft ...", ST_NONE = "Austausch nicht möglich: Kanal gesperrt, keine Gilde oder Gruppe",
    ST_ALONE = "Verbunden. Noch keine anderen Rezensenten entdeckt.", ST_QUIET = "Verbunden. Gerade ist kein anderer Rezensent aktiv.",
    ST_ONE = "1 Rezensent aktiv", ST_MANY = "%d Rezensenten aktiv", ST_REV_ONE = "1 Rezension von Spielern", ST_REV = "%d Rezensionen von Spielern",
    NO_ZONE = "Dieses Gebiet kann hier nicht bestimmt werden.",
    LOADED = "geladen. Öffnen mit /rma", DEC = ",",
}
local en = {
    TOP = "Top", ALL_ZONES = "All of Azeroth", ZONE = "Zone: %s", PICK_ZONE = "Pick a zone:", OTHER_ZONE = "No zone",
    NO_TOP = "Nobody has rated anything here yet.", BY = "by %s", MORE = "More ...", HIDE_PLAYER = "Hide this player",
    CARD = "Show as picture card", REPORT = "Report", REPORT_WHY = "Why do you want to report this review?",
    REPORT_COPY = "Copy the link and submit", REPORT_HOW = "Press Ctrl+C, paste the link into your browser and press Submit there. You do not need an account. This sends the author's name and text to Google Forms.",
    REPORT_KEYS = "Press Ctrl+C to copy.", REPORT_DONE = "Done, hide this review", REPORT_THANKS = "Thank you! You will no longer see this review.",
    REMOVED = "Removed by the admin", SLOGAN_foe = "You died. Now leave a review.", SLOGAN_npc = "Azeroth now has customer service. Sadly.", SLOGAN_zone = "Lovely area. Too many wolves.",
    SCREENSHOT = "Screenshot", CLOSE = "Close", HIDE_NAME = "Hide name", SHOW_NAME = "Show name",
    MODEL_HINT = "Mouse wheel: zoom, drag: rotate", BUG = "Report a bug (GitHub)", BUG_HOW = "Press Ctrl+C and paste the link into your browser. You need a GitHub account.",
    SHOT_DONE = "Screenshot saved (Screenshots folder).", SHOT_MANUAL = "Please use the Print Screen key.",
    ADMIN_REMOVE = "Admin: remove for everyone", ADMIN_BAN = "Admin: ban author for everyone", ADMIN_SURE = "Really ban %s for everyone?",
    ADMIN_DONE = "Done and sent. Undo: /rma admin", ADMIN_ONLY = "Only the admin can do that.",
    ADMIN_TITLE = "Moderation", ADMIN_EMPTY = "Nothing removed or banned yet.", ADMIN_HINT = "Click to undo or to remove again.",
    ADMIN_EXPORT = "Copy ban list for the next update", ADMIN_BANNED = "Banned: %s", ADMIN_REMOVED = "Removed: %s, by %s", ADMIN_FREE = "Restored,",
    HIDDEN = "%s is now hidden. Undo this in the options.", UNHIDE = "Show hidden players again (%d)",
    SCROLL = "%d to %d of %d, use the mouse wheel", THUMBS = "%d thumbs up received",
    OPT_SYNC = "Exchange reviews and thumbs with other players",
    SYNC_OFF = "Exchange: off.", SYNC_CHANNEL = "Exchange: active.", SYNC_ECHO = "Exchange: channel open, nobody heard yet.", SYNC_GROUP = "Exchange: guild and group only.",
    SYNC_NONE = "Exchange: channel blocked, no guild or group.", SYNC_WAIT = "Exchange: connecting ...",
    SYNC_PEERS = "Active users: %d", SYNC_INFO = "While exchanging, others see your character name, your reviews and your thumbs.",
    SYNC_FIRST = "New: reviews and thumbs are shared with other players, together with your character name. Turn off: /rma, Options.",
    REVIEW = "Reviews", MINE = "Mine", OPTIONS = "Options",
    WRITE = "Write a review", EDIT = "Edit your review",
    PUBLISH = "Publish", CANCEL = "Cancel", RANDOM = "Random",
    MODE_PHRASES = "Phrases", MODE_FREE = "Your own text", FREE_HINT = "Write your review ...",
    SHARE = "Share in chat", DELETE = "Delete", RATE_ZONE = "Rate this zone",
    RATE = "Rate", CHANGE = "Change",
    NO_TARGET = "Target an NPC or enemy,\nor rate the zone you are in.",
    NO_REVIEWS = "No reviews yet.\nBe the first!",
    NO_MINE = "You have not rated anything yet.\nHogger is waiting.",
    ONE = "%d review", MANY = "%d reviews", JOKE_ONE = "%d joke review", JOKE_MANY = "%d joke reviews", JOKE = "Joke review",
    PICK_STARS = "Click the stars:",
    SLOT1 = "Impression", SLOT2 = "Experience", SLOT3 = "Verdict",
    OWNER = "Response from the owner", YOU = "You", PREVIEW = "Preview",
    DEATH_1 = "How was your visit to\n%s?", DEATH_2 = "Back already? How was it this time at\n%s?",
    DEATH_3 = "Third time is the charm! Loyalty card for\n%s?", DEATH_5 = "You are now a regular guest of\n%s!",
    DEATH_10 = "Thank you for your many years of loyalty to\n%s!", DEATH_N = "Visit number %d to\n%s. How was it?",
    DEATH_TEST = "Target an NPC or enemy and type /rma death again.", LATER = "Later",
    OPT_TOOLTIP = "Show stars in tooltips",
    OPT_BUTTON = "Show the Rate button when targeting",
    OPT_DEATH = "Ask for a rating after a death",
    OPT_NPC = "Show the bundled joke reviews",
    HINT = "Hold the right mouse button to move the Rate button.\nCommands: /rma  -  /rma zone  -  /rma reset  -  /rma debug",
    LEVEL = "Local expert level %d: %s", NEXT = "%d more until the next level", MAXED = "Highest level reached",
    LEVELS = { "Tourist", "Casual complainer", "Regular", "Food critic", "Terror of innkeepers", "Starmaker of Azeroth" },
    LEVELUP = "New level: %s!",
    CHAT = "%s: %d out of 5 stars. %s", NOT_NPC = "Players and pets cannot be rated.",
    RESET = "Window positions reset.", ALT_NOTE = "This review belongs to your character %s. Others will see the change once you play that character again.",
    DAILY = "Review of the day", DAILY_CHAT = "Review of the day: %s %s \"%s\" (by %s). Take a look: /rma",
    THUMB_ONE = "Your review of %s got a new thumbs up!", THUMB_MANY = "Your review of %s got %d new thumbs up!",
    THUMB_ALL = "Your reviews got %d new thumbs up, most of them for %s!",
    OPT_NEWS = "Announce the review of the day and new thumbs in chat",
    ST_OFF = "Exchange is off. Turn it on in the options", ST_WAIT = "Exchange: connecting ...", ST_RETRY = "The channel does not answer. Trying again ...", ST_NONE = "No exchange possible: channel blocked, no guild or group",
    ST_ALONE = "Connected. No other reviewers found yet.", ST_QUIET = "Connected. No other reviewer is active right now.",
    ST_ONE = "1 reviewer active", ST_MANY = "%d reviewers active", ST_REV_ONE = "1 player review", ST_REV = "%d player reviews",
    NO_ZONE = "This zone cannot be identified here.",
    LOADED = "loaded. Open with /rma", DEC = ".",
}
ns.lang = (GetLocale() == "deDE") and "de" or "en"
ns.L = (ns.lang == "de") and de or en
ns.locales = { de = de, en = en }
local L = ns.L

ns.LEVEL_AT = { 0, 3, 10, 25, 50, 100 }

function ns.Print(msg) print("|cffffd100Rate My Azeroth|r: " .. msg) end

-- Forever kann Werte "geheim" zurückgeben. Vergleiche damit lösen Fehler aus,
-- deshalb werden solche Werte hier grundsätzlich als "unbekannt" behandelt.
function ns.Safe(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local Safe = ns.Safe

function ns.NpcID(guid)
    guid = Safe(guid)
    if type(guid) ~= "string" then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
    return tonumber(id)
end

-- Gegner oder freundlich? Sind die Werte gesperrt, entscheidet, ob gerade gekämpft wird
function ns.UnitCtx(unit)
    local a = UnitCanAttack("player", unit)
    if issecretvalue and issecretvalue(a) then
        local f = UnitIsFriend("player", unit)
        if issecretvalue(f) then return InCombatLockdown() and "foe" or "npc" end
        return f and "npc" or "foe"
    end
    return a and "foe" or "npc"
end

-- Liefert { key, name, ctx } für eine Einheit oder nil
function ns.SubjectFromUnit(unit)
    local id = ns.NpcID(UnitGUID(unit))
    if not id or Safe(UnitPlayerControlled(unit)) then return nil end
    local name = Safe(UnitName(unit))
    if type(name) ~= "string" or name == "" then return nil end
    return { key = "N:" .. id, name = name, z = ns.CurrentZone(), ctx = ns.UnitCtx(unit) }
end

-- Karten-ID des Gebiets; kleine Höhlenkarten (Typ 5) zählen zum Gebiet darüber
function ns.CurrentZone()
    local map = Safe(C_Map.GetBestMapForUnit("player"))
    local info = map and C_Map.GetMapInfo(map)
    while info and info.mapType == 5 and (info.parentMapID or 0) > 0 do
        map = info.parentMapID
        info = C_Map.GetMapInfo(map)
    end
    return info and map or nil
end

function ns.SubjectFromZone()
    local map = ns.CurrentZone()
    local info = map and C_Map.GetMapInfo(map)
    if not info or not info.name then return nil end
    return { key = "Z:" .. map, name = info.name, z = map, ctx = "zone" }
end

function ns.Now() return GetServerTime and GetServerTime() or time() end

-- Name des gespielten Charakters und der volle Name, unter dem andere ihn sehen
function ns.Char() return Safe((UnitName("player"))) or "?" end
function ns.FullName(char) return ns.db.full[char] or char end

-- Nächster Stand: immer höher als der vorige, auch bei verstellter Uhr
local function NextRev(old) return math.max(ns.Now(), (old or 0) + 1) end

function ns.InitDB()
    RateMyAzerothDB = RateMyAzerothDB or {}
    local db = RateMyAzerothDB
    for _, k in ipairs({ "reviews", "options", "pos", "others", "votes", "myvotes", "blocked", "gone", "tomb", "full", "mod", "reported", "deaths" }) do db[k] = db[k] or {} end
    -- Umstieg von 0.3.0 und älter: eigene Rezensionen bleiben, fremde Daten kommen neu
    if (db.version or 1) < 2 then
        db.others, db.votes, db.blocked, db.uid = {}, {}, {}, nil
        for rid in pairs(db.myvotes) do if not rid:find("#@", 1, true) then db.myvotes[rid] = nil end end
    end
    db.version = 2
    for k, v in pairs({ sync = true, tooltip = true, button = true, death = true, bundled = true, news = true }) do
        if db.options[k] == nil then db.options[k] = v end
    end
    ns.db = db
    ns.Prune()
end

-- Alte eigene Einträge ohne Verfasser gehören dem Charakter, der sich gerade einloggt
function ns.AdoptOwn()
    for _, r in pairs(ns.db.reviews) do r.a, r.v = r.a or ns.Char(), r.v or r.t or 1 end
    for _, v in pairs(ns.db.myvotes) do v.a = v.a or ns.Char() end
end

function ns.CountMine()
    local n = 0
    for _ in pairs(ns.db.reviews) do n = n + 1 end
    return n
end

function ns.Level(n)
    local lvl = 1
    for i, need in ipairs(ns.LEVEL_AT) do if n >= need then lvl = i end end
    return lvl, L.LEVELS[lvl], ns.LEVEL_AT[lvl + 1] and (ns.LEVEL_AT[lvl + 1] - n)
end

function ns.Bundled(key)
    return ns.db.options.bundled and ns.BUNDLED[key] or nil
end

---------------------------------------------------------------- Daumen
function ns.Votes(rid)
    local up, down = 0, 0
    for who, n in pairs(ns.db.votes[rid] or {}) do
        local v = ns.VoteValue(n)
        if v ~= 0 and not ns.db.blocked[who] and not ns.AuthorBanned(who) then if v > 0 then up = up + 1 else down = down + 1 end end
    end
    local my = ns.db.myvotes[rid] and ns.db.myvotes[rid].v or 0
    if my > 0 then up = up + 1 elseif my < 0 then down = down + 1 end
    return up, down, my
end

-- Nochmal auf denselben Daumen klicken nimmt ihn zurück
function ns.Vote(rid, v)
    local old = ns.db.myvotes[rid]
    ns.db.myvotes[rid] = { v = (old and old.v == v) and 0 or v, t = NextRev(old and old.t), a = old and old.a or ns.Char() }
    ns.dirty = true
    ns.SendVote(rid)
end

---------------------------------------------------------------- Rezensionen zusammenstellen
ns.BURY = -5 -- ab diesem Stand (hoch minus runter) verschwindet eine fremde Rezension

local function Entry(key, uid, r, mine)
    local rid = key .. "#" .. uid
    local up, down, my = ns.Votes(rid)
    return { rid = rid, key = key, uid = uid, s = r.s, r = r, t = r.t or 0, mine = mine, up = up, down = down, my = my }
end

local function Better(a, b)
    local x, y = a.up - a.down, b.up - b.down
    if x ~= y then return x > y end
    if a.up ~= b.up then return a.up > b.up end
    if a.t ~= b.t then return a.t > b.t end
    return a.rid < b.rid
end

-- Alle sichtbaren Rezensionen zu einem Ziel, die eigene zuerst
function ns.List(key)
    local out = {}
    for i, r in ipairs(ns.Bundled(key) or {}) do
        local e = Entry(key, "@" .. i, r)
        e.bundled = true
        out[#out + 1] = e
    end
    for uid, r in pairs(ns.db.others[key] or {}) do
        if not ns.IsHidden(key, uid, r) then out[#out + 1] = Entry(key, uid, r) end
    end
    for i = #out, 1, -1 do if out[i].up - out[i].down <= ns.BURY then table.remove(out, i) end end
    if ns.db.reviews[key] then out[#out + 1] = Entry(key, ns.FullName(ns.db.reviews[key].a), ns.db.reviews[key], true) end
    table.sort(out, function(a, b)
        if (a.mine or false) ~= (b.mine or false) then return a.mine or false end
        return Better(a, b)
    end)
    return out
end

function ns.EntryText(e) return e.bundled and e.r.text[ns.lang] or ns.ReviewText(e.r) end
function ns.EntryBy(e) return e.mine and ns.L.YOU or e.bundled and e.r.by[ns.lang] or e.r.a end
-- "foe", "npc" oder "zone"
function ns.EntryCtx(e)
    if e.r.c then return e.r.c end
    if e.key:sub(1, 1) == "Z" then return "zone" end
    return ns.FRIENDLY[tonumber(e.key:sub(3))] and "npc" or "foe"
end
function ns.EntryReply(e)
    if e.bundled then
        if e.r.reply then return e.r.reply[ns.lang] end
        return ns.OwnerReply({ s = e.s, r = 1, c = ns.EntryCtx(e) }, e.key)
    end
    return ns.OwnerReply(e.r, e.key)
end

local function MapName(z)
    local info = z and C_Map.GetMapInfo(z)
    return info and info.name
end

function ns.SubjectName(key, r)
    if key:sub(1, 1) == "Z" then return MapName(tonumber(key:sub(3))) or r.n or key end
    local mine, npc = ns.db.reviews[key], ns.NPC[tonumber(key:sub(3))]
    return mine and mine.n or npc and (ns.lang == "de" and npc[2] or npc[3]) or r.n or key
end

-- Gebietsname in der Sprache des Spielers
function ns.ZoneName(key, r)
    if key:sub(1, 1) == "Z" then return MapName(tonumber(key:sub(3))) or ns.L.OTHER_ZONE end
    local npc = ns.NPC[tonumber(key:sub(3))]
    return npc and C_Map.GetAreaInfo(npc[1]) or MapName(r.z) or ns.L.OTHER_ZONE
end

-- Beste Rezensionen je Gebiet: { ["Brachland"] = { Einträge } }
local cacheZones, cacheAll
function ns.TopByZone()
    if cacheZones and not ns.dirty then return cacheZones, cacheAll end
    local zones, keys = {}, {}
    if ns.db.options.bundled then for k in pairs(ns.BUNDLED) do keys[k] = true end end
    for k in pairs(ns.db.others) do keys[k] = true end
    for k in pairs(ns.db.reviews) do keys[k] = true end
    local all = {}
    for key in pairs(keys) do
        for _, e in ipairs(ns.List(key)) do
            local z = ns.ZoneName(key, e.r)
            zones[z] = zones[z] or {}
            table.insert(zones[z], e)
            all[#all + 1] = e
        end
    end
    for _, l in pairs(zones) do table.sort(l, Better) end
    table.sort(all, Better)
    cacheZones, cacheAll, ns.dirty = zones, all, false
    return zones, all
end

function ns.ThumbsReceived()
    local n = 0
    for key, r in pairs(ns.db.reviews) do n = n + (ns.Votes(key .. "#" .. ns.FullName(r.a))) end
    return n
end

-- Durchschnitt der Spieler. Spaß-Rezensionen zählen nur, solange es keine echten gibt (joke = true)
function ns.Average(key)
    local sum, n, jsum, jn = 0, 0, 0, 0
    for _, e in ipairs(ns.List(key)) do
        if e.bundled then jsum, jn = jsum + e.s, jn + 1 else sum, n = sum + e.s, n + 1 end
    end
    if n > 0 then return sum / n, n, false end
    if jn > 0 then return jsum / jn, jn, true end
    return nil, 0
end

function ns.Stars(value, size)
    size = size or 14
    local half, out = math.floor(value * 2 + 0.5), ""
    for i = 1, 5 do
        local f = (half >= i * 2) and "star_full" or (half == i * 2 - 1) and "star_half" or "star_empty"
        out = out .. "|T" .. ns.MEDIA .. f .. ":" .. size .. ":" .. size .. "|t"
    end
    return out
end

function ns.AvgText(avg, n, joke)
    return (string.format("%.1f", avg):gsub("%.", L.DEC)) .. " (" .. string.format(joke and (n == 1 and L.JOKE_ONE or L.JOKE_MANY) or (n == 1 and L.ONE or L.MANY), n) .. ")"
end

function ns.Compose(ctx, p)
    local set, out = ns.PHRASES[ctx], {}
    for slot = 1, 3 do
        local e = set[slot][p[slot]]
        if e then out[#out + 1] = e[ns.lang] end
    end
    return table.concat(out, " ")
end

-- Text einer Rezension: eigener Text (gefiltert) oder Bausteine
function ns.ReviewText(r)
    if r.x then return ns.Filter(r.x) end
    return ns.Compose(r.c, r.p)
end

function ns.OwnerReply(r, key)
    -- Bekannte NPCs antworten mit eigenen Sprüchen
    local own = key and key:sub(1, 1) == "N" and ns.NPC_REPLIES[tonumber(key:sub(3))]
    if own then
        local low, high = own.low, own.high
        if r.s == 3 then
            local i = (r.r - 1) % (#low + #high) + 1
            return (low[i] or high[i - #low])[ns.lang]
        end
        local own2 = r.s < 3 and low or high
        return own2[(r.r - 1) % #own2 + 1][ns.lang]
    end
    -- Freundliche NPCs haben eigene Antworten, sie wohnen selten in Höhlen
    local all = r.c == "npc" and ns.REPLIES_NPC or ns.REPLIES
    local pool = all[r.c == "zone" and "zone" or (r.s <= 2 and "low" or r.s == 3 and "mid" or "high")]
    return pool[(r.r - 1) % #pool + 1][ns.lang]
end

-- Gehört die Rezension einem anderen eigenen Charakter? Dann verschickt erst der die Änderung
local function AltNote(owner)
    if ns.db.options.sync and owner ~= ns.Char() then ns.Print(L.ALT_NOTE:format(ns.FullName(owner))) end
end

function ns.Save(subject, stars, phrases, free)
    local before = ns.Level(ns.CountMine())
    local key = subject.key
    local old, gone = ns.db.reviews[key], ns.db.gone[key]
    local rev = NextRev(math.max(old and old.v or 0, gone and gone.v or 0))
    ns.db.gone[key] = nil
    ns.dirty = true
    ns.db.reviews[key] = {
        v = rev, a = old and old.a or gone and gone.a or ns.Char(),
        s = stars, p = { phrases[1], phrases[2], phrases[3] }, c = subject.ctx,
        n = subject.name, z = subject.z, x = free and ns.Cut(ns.Filter(free), 400) or nil, t = time(), r = math.random(1, 1000),
    }
    ns.SendReview(key)
    AltNote(ns.db.reviews[key].a)
    local after, title = ns.Level(ns.CountMine())
    if after > before then ns.Print(L.LEVELUP:format(title)) end
end

function ns.Delete(key)
    local r = ns.db.reviews[key]
    if not r then return end
    ns.db.gone[key] = { v = NextRev(r.v), a = r.a }
    ns.db.reviews[key] = nil
    ns.dirty = true
    ns.SendDelete(key)
    AltNote(r.a)
end

function ns.ShareText(key)
    local r = ns.db.reviews[key]
    return r and ns.Cut(L.CHAT:format(r.n, r.s, ns.ReviewText(r)), 255)
end
