-- Rate My Azeroth - Ereignisse, Tooltip und Befehle
local ADDON, ns = ...
local L = ns.L
local inCombat, combatEnd = false, 0

---------------------------------------------------------------- Wer war es?
-- Das Kampfprotokoll ist für Addons gesperrt. Deshalb wird aus dem geschlossen, was sichtbar ist:
-- aktuelles Ziel, Ziel des Begleiters, Gegner mit Namensplakette, die den Spieler im Visier haben,
-- und zuletzt der letzte bekannte Gegner dieses Kampfes.
local lastFoe -- { s = Ziel, lost = Zeitpunkt, seit dem es nicht mehr im Ziel ist }

local function Foe(unit)
    local s = ns.SubjectFromUnit(unit)
    if s and s.ctx == "foe" then return s end
end

-- Gegner mit Namensplakette, der den Spieler im Ziel hat
local function Attacker()
    for i = 1, 40 do
        local unit = "nameplate" .. i
        if ns.Safe(UnitExists(unit)) and ns.Safe(UnitIsUnit(unit .. "target", "player")) then
            local s = Foe(unit)
            if s then return s end
        end
    end
end

local function RememberFoe()
    local s = Foe("target")
    if s then lastFoe = { s = s }
    elseif lastFoe and not lastFoe.lost then lastFoe.lost = GetTime() end
end

local function FindKiller()
    local s = Foe("target")
    if s then return s, "target" end
    s = Attacker()
    if s then return s, "nameplate" end
    s = Foe("pettarget")
    if s then return s, "pet" end
    if lastFoe and (not lastFoe.lost or GetTime() - lastFoe.lost <= 30) then return lastFoe.s, "last" end
end

local MILESTONE = { [1] = true, [2] = true, [3] = true, [5] = true, [10] = true, [25] = true, [50] = true, [100] = true }

-- Bleibt gespeichert, damit /rma debug auch nach einem /reload noch hilft
local function Log(text) ns.db.lastDeath = date("%H:%M:%S") .. "  " .. text end

local function OnDeath(how1)
    if not ns.db.options.death then return Log("option off") end
    if not inCombat and GetTime() - combatEnd > 5 then return Log("no combat (" .. how1 .. ")") end
    local ok, s, how = pcall(FindKiller)
    if not ok then
        Log("error: " .. tostring(s))
        s, how = lastFoe and lastFoe.s, "last"
    end
    lastFoe = nil
    if not s then
        if ok then Log("no enemy found (" .. how1 .. ")") end
        return
    end
    local n = (ns.db.deaths[s.key] or 0) + 1
    ns.db.deaths[s.key] = n
    -- Schon bewertet? Dann nur noch bei runden Besuchen nachhaken
    if ns.db.reviews[s.key] and not MILESTONE[n] then return Log(s.name .. ", " .. n .. ", quiet") end
    if ok then Log(s.name .. ", " .. n .. " (" .. how .. ", " .. how1 .. ")") end
    ns.AskAfterDeath(s, n)
end

---------------------------------------------------------------- Bin ich tot?
-- Doppelt gesichert: über das Ereignis und zusätzlich durch Nachsehen, falls es ausbleibt
local wasDead
local function CheckDeath(source)
    local dead = ns.Safe(UnitIsDeadOrGhost("player"))
    if source == "event" then dead = true end
    if not dead then wasDead = false return end
    if wasDead then return end
    -- Totstellen ist kein Tod; ein Geist ist aber sicher einer
    if UnitIsFeignDeath and ns.Safe(UnitIsFeignDeath("player")) and not ns.Safe(UnitIsGhost("player")) then return end
    wasDead = true
    OnDeath(source)
end

local function Watch()
    if not wasDead then
        if ns.Safe(UnitAffectingCombat("player")) then inCombat = true
        elseif inCombat and not InCombatLockdown() then inCombat, combatEnd = false, GetTime() end
        if inCombat then
            RememberFoe()
            if not lastFoe or lastFoe.lost then
                local ok, s = pcall(Attacker)
                if ok and s then lastFoe = { s = s, lost = GetTime() } end
            end
        end
    end
    CheckDeath("watch")
end

local function AddTooltip(tooltip, data)
    if tooltip ~= GameTooltip or not ns.db or not ns.db.options.tooltip then return end
    local id = ns.NpcID(data and data.guid)
    if not id then return end
    local avg, n, joke = ns.Average("N:" .. id)
    if avg then tooltip:AddLine(ns.Stars(avg, 13) .. " " .. ns.AvgText(avg, n, joke), 1, 0.82, 0) end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= ADDON then return end
        self:UnregisterEvent("ADDON_LOADED")
        ns.InitDB()
        for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_DEAD" }) do
            self:RegisterEvent(e)
        end
        if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, AddTooltip)
        end
    elseif event == "PLAYER_LOGIN" then
        ns.AdoptOwn()
        ns.Print(ns.VERSION .. " " .. L.LOADED)
        if ns.db.options.sync and not ns.db.syncSeen then
            ns.db.syncSeen = true
            ns.Print(L.SYNC_FIRST)
        end
        ns.SyncStart()
        ns.NewsStart()
        -- Wer schon als Geist einloggt, wird nicht gefragt
        wasDead = ns.Safe(UnitIsDeadOrGhost("player")) or false
        C_Timer.NewTicker(0.5, Watch)
    elseif event == "PLAYER_DEAD" then
        CheckDeath("event")
    else
        if event == "PLAYER_REGEN_DISABLED" then inCombat = true end
        if event == "PLAYER_REGEN_ENABLED" then inCombat, combatEnd = false, GetTime() end
        if not wasDead then RememberFoe() end
        -- PLAYER_REGEN_DISABLED kommt kurz vor der Kampfsperre, deshalb einen Moment warten
        if event == "PLAYER_REGEN_DISABLED" then C_Timer.After(0, ns.UpdateTargetButton) else ns.UpdateTargetButton() end
    end
end)

SLASH_RATEMYAZEROTH1 = "/rma"
SLASH_RATEMYAZEROTH2 = "/ratemyazeroth"
SlashCmdList.RATEMYAZEROTH = function(msg)
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "zone" then ns.OpenZone()
    elseif msg == "debug" then ns.ToggleDebug()
    elseif msg == "death" or msg == "tod" then
        -- Vorschau ohne zu sterben
        local s = ns.SubjectFromUnit("target")
        if s then ns.AskAfterDeath(s, 1) else ns.Print(L.DEATH_TEST) end
    elseif msg == "bug" then ns.OpenBug()
    elseif msg == "admin" then ns.ToggleAdmin()
    elseif msg == "reset" then ns.ResetPositions()
    else ns.Toggle() end
end

function RateMyAzeroth_OnAddonCompartmentClick() ns.Toggle() end
