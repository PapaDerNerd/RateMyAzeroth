-- Rate My Azeroth - "Mehr"-Menü, Melden, Bildkarte, Admin-Liste
local _, ns = ...
local L = ns.L
local Panel, Text, Btn = ns.ui.Panel, ns.ui.Text, ns.ui.Btn
local DW = 380

---------------------------------------------------------------- Menü und Melden
local dlg
local function Build()
    dlg = CreateFrame("Frame", "RateMyAzerothDialog", UIParent, "BackdropTemplate")
    dlg:SetSize(DW, 300)
    dlg:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    dlg:SetFrameStrata("DIALOG")
    dlg:EnableMouse(true)
    Panel(dlg, 0.07, 0.05, 0.03, 1, 0.8, 0.62, 0.2)
    tinsert(UISpecialFrames, "RateMyAzerothDialog")
    dlg.title = Text(dlg, "GameFontNormal", DW - 60, "CENTER")
    dlg.title:SetPoint("TOP", 0, -14)
    dlg.info = Text(dlg, "GameFontHighlightSmall", DW - 40, "CENTER")
    dlg.info:SetPoint("TOP", dlg.title, "BOTTOM", 0, -8)
    local close = CreateFrame("Button", nil, dlg, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function() dlg:Hide() end)
    dlg.btns = {}
    for i = 1, 6 do
        dlg.btns[i] = Btn(dlg, DW - 40, 30, "", function(self) self.run() end)
    end
    dlg.box = CreateFrame("Frame", nil, dlg, "BackdropTemplate")
    dlg.box:SetSize(DW - 40, 30)
    Panel(dlg.box, 0.02, 0.02, 0.02, 1)
    dlg.edit = CreateFrame("EditBox", nil, dlg.box)
    dlg.edit:SetPoint("TOPLEFT", 8, -4)
    dlg.edit:SetPoint("BOTTOMRIGHT", -8, 4)
    dlg.edit:SetAutoFocus(false)
    dlg.edit:SetFontObject("GameFontHighlightSmall")
    -- Der Link soll nur kopiert werden können, nicht versehentlich verändert
    dlg.edit:SetScript("OnTextChanged", function(s)
        if s.keep and s:GetText() ~= s.keep then s:SetText(s.keep); s:HighlightText() end
    end)
    dlg.edit:SetScript("OnEscapePressed", function() dlg:Hide() end)
    dlg.edit:SetScript("OnMouseUp", function(s) s:SetFocus(); s:HighlightText() end)
end

local function Lay(title, info, buttons, link)
    if not dlg then Build() end
    dlg.title:SetText(title)
    dlg.info:SetText(info)
    local y = 14 + dlg.title:GetStringHeight() + 8 + dlg.info:GetStringHeight() + 16
    dlg.box:SetShown(link ~= nil)
    dlg.edit.keep = nil
    if link then
        dlg.box:ClearAllPoints()
        dlg.box:SetPoint("TOP", 0, -y)
        dlg.edit:SetText(link)
        dlg.edit.keep = link
        y = y + 42
    end
    for i, b in ipairs(dlg.btns) do
        local def = buttons[i]
        b:SetShown(def ~= nil)
        if def then
            b.label:SetText(def[1])
            b.run = def[2]
            b:ClearAllPoints()
            b:SetPoint("TOP", 0, -y)
            y = y + 36
        end
    end
    dlg:SetHeight(y + 12)
    dlg:Show()
    if link then dlg.edit:SetFocus(); dlg.edit:HighlightText() end
end

local function Close() dlg:Hide(); ns.Refresh() end

local function AskReason(e)
    local b = {}
    for i, r in ipairs(ns.REASONS) do
        b[i] = { r[ns.lang], function()
            Lay(L.REPORT_COPY, L.REPORT_HOW, { { L.REPORT_DONE, function()
                ns.db.reported[e.rid] = e.r.v
                ns.Print(L.REPORT_THANKS)
                Close()
            end } }, ns.ReportLink(e, i))
        end }
    end
    Lay(L.REPORT_WHY, ns.EntryText(e), b)
end

function ns.OpenMore(e, name)
    local b = { { L.CARD, function() dlg:Hide(); ns.ShowCard(e, name) end } }
    if not e.mine and not e.bundled then
        b[2] = { L.REPORT, function() AskReason(e) end }
        b[3] = { L.HIDE_PLAYER, function()
            ns.db.blocked[e.uid] = e.uid
            ns.Print(L.HIDDEN:format(e.uid))
            Close()
        end }
        if ns.IsAdmin() then
            b[4] = { "|cffff7060" .. L.ADMIN_REMOVE .. "|r", function()
                ns.Moderate("R~" .. e.key .. "~" .. e.uid, 1, e.r.v, name)
                ns.Print(L.ADMIN_DONE)
                Close()
            end }
            b[5] = { "|cffff7060" .. L.ADMIN_BAN .. "|r", function()
                Lay(L.ADMIN_SURE:format(e.uid), "", { { L.ADMIN_BAN, function()
                    ns.Moderate("A~" .. e.uid, 1)
                    ns.Print(L.ADMIN_DONE)
                    Close()
                end }, { L.CANCEL, function() dlg:Hide() end } })
            end }
        end
    end
    Lay(name, L.BY:format(ns.EntryBy(e)), b)
end

function ns.OpenBug()
    Lay(L.BUG, L.BUG_HOW, { { L.CLOSE, function() dlg:Hide() end } }, ns.BugLink())
end

---------------------------------------------------------------- Bildkarte
local card
local CW = 420
local function BuildCard()
    -- Ohne UIParent als Eltern, damit die Karte sichtbar bleibt, wenn der Screenshot die Oberfläche ausblendet
    card = CreateFrame("Frame", "RateMyAzerothCard", nil, "BackdropTemplate")
    card:SetFrameStrata("DIALOG")
    card:SetSize(CW, 400)
    card:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    card:EnableMouse(true)
    Panel(card, 0.07, 0.05, 0.03, 1, 1, 0.78, 0.2)
    tinsert(UISpecialFrames, "RateMyAzerothCard")
    card.brand = Text(card, "GameFontNormalLarge", CW - 40, "CENTER")
    card.brand:SetPoint("TOP", 0, -16)
    card.brand:SetText("RATE MY AZEROTH")
    card.model = CreateFrame("PlayerModel", nil, card)
    card.model:SetSize(CW - 60, 190)
    card.model:SetPoint("TOP", 0, -44)
    -- Platz für das 3D-Bild gibt es erst, wenn es wirklich geladen ist
    card.model:SetScript("OnModelLoaded", function()
        if not card.wanted then return end
        card.hasModel = true
        card:Pose()
        card:Lay()
    end)
    -- Zoomen und drehen, weil jedes Modell andere Maße hat
    card.model:EnableMouse(true)
    card.model:EnableMouseWheel(true)
    card.model:SetScript("OnMouseWheel", function(_, d)
        card.zoom = math.max(0.4, math.min(4, card.zoom * (d > 0 and 0.9 or 1.11)))
        card:Pose()
    end)
    card.model:SetScript("OnMouseDown", function() card.dragX = GetCursorPosition() end)
    card.model:SetScript("OnMouseUp", function() card.dragX = nil end)
    card.model:SetScript("OnUpdate", function()
        if not card.dragX then return end
        local x = GetCursorPosition()
        card.turn = card.turn + (x - card.dragX) * 0.01
        card.dragX = x
        card:Pose()
    end)
    card.name = Text(card, "GameFontNormalLarge", CW - 40, "CENTER")
    card.stars = Text(card, "GameFontHighlight", CW - 40, "CENTER")
    card.text = Text(card, "GameFontHighlightLarge", CW - 60, "CENTER")
    card.by = Text(card, "GameFontDisable", CW - 40, "CENTER")
    card.reply = Text(card, "GameFontHighlight", CW - 80, "CENTER")
    card.reply:SetTextColor(0.8, 0.76, 0.64)
    card.votes = Text(card, "GameFontNormal", CW - 40, "CENTER")
    card.slogan = Text(card, "GameFontNormalSmall", CW - 40, "CENTER")
    card.bar = CreateFrame("Frame", nil, card)
    card.bar:SetSize(CW, 28)
    card.bar:SetPoint("TOP", card, "BOTTOM", 0, -8)
    card.shot = Btn(card.bar, 130, 28, L.SCREENSHOT, function() card:Shoot() end)
    card.shot:SetPoint("LEFT", 0, 0)
    card.who = Btn(card.bar, 150, 28, "", function() ns.db.cardAnon = not ns.db.cardAnon; card:Fill() end)
    card.who:SetPoint("CENTER", 0, 0)
    local close = Btn(card.bar, 110, 28, L.CLOSE, function() card:Hide() end)
    close:SetPoint("RIGHT", 0, 0)

    card.hint = Text(card.bar, "GameFontDisableSmall", CW, "CENTER")
    card.hint:SetPoint("TOP", 0, -34)

    function card:Pose()
        local m = self.model
        if m.SetCamDistanceScale then m:SetCamDistanceScale(self.zoom) end
        if m.SetFacing then m:SetFacing(self.turn) end
    end
    function card:Lay()
        self.hint:SetText(self.hasModel and L.MODEL_HINT or "")
        local y = 44
        self.model:SetAlpha(self.hasModel and 1 or 0)
        if self.hasModel then y = y + 198 end
        for _, p in ipairs({ { self.name, 6 }, { self.stars, 12 }, { self.text, 8 }, { self.by, 14 }, { self.reply, 14 }, { self.votes, 16 }, { self.slogan, 14 } }) do
            local h = p[1]:GetStringHeight()
            p[1]:ClearAllPoints()
            p[1]:SetPoint("TOP", 0, -y)
            if h > 0 then
                -- Der Spruch unten braucht immer etwas Luft
                if p[1] == self.slogan then y = y + 8; p[1]:ClearAllPoints(); p[1]:SetPoint("TOP", 0, -y) end
                y = y + h + p[2]
            end
        end
        self:SetHeight(y)
    end
    function card:Fill()
        local e = self.entry
        self.name:SetText(self.subject)
        self.slogan:SetText(L["SLOGAN_" .. ns.EntryCtx(e)])
        self.stars:SetText(ns.Stars(e.s, 26))
        self.text:SetText("\"" .. ns.EntryText(e) .. "\"")
        local by = e.mine and e.r.a and ns.FullName(e.r.a) or ns.EntryBy(e)
        self.by:SetText(ns.db.cardAnon and "" or "- " .. by .. " -")
        local reply = ns.EntryReply(e)
        self.reply:SetText(reply and ("|cffffd100" .. L.OWNER .. ":|r\n" .. reply) or "")
        self.votes:SetText(e.up + e.down > 0 and ("|T" .. ns.MEDIA .. "thumb_up:16:16|t " .. e.up .. "    |T" .. ns.MEDIA .. "thumb_down:16:16|t " .. e.down) or "")
        self.who.label:SetText(ns.db.cardAnon and L.SHOW_NAME or L.HIDE_NAME)
        self:Lay()
    end
    function card:Shoot()
        if not Screenshot then return ns.Print(L.SHOT_MANUAL) end
        if self.busy then return end
        self.busy = true
        self.bar:Hide()
        -- Oberfläche nur unsichtbar machen, nicht schließen; im Kampf bleibt sie zur Sicherheit sichtbar
        local alpha = not InCombatLockdown() and UIParent:GetAlpha() or nil
        if alpha then UIParent:SetAlpha(0) end
        C_Timer.After(0.2, function() pcall(Screenshot) end)
        C_Timer.After(0.9, function()
            if alpha then UIParent:SetAlpha(alpha > 0 and alpha or 1) end
            card.busy = false
            card.bar:Show()
            ns.Print(L.SHOT_DONE)
        end)
    end
end

function ns.ShowCard(e, name)
    if not card then BuildCard() end
    ns.HideMain()
    card.entry, card.subject = e, name
    card.wanted, card.hasModel = nil, false
    card.zoom, card.turn, card.dragX = 1.45, 0.25, nil
    card.bar:Show()
    card:SetScale(1.25 * UIParent:GetEffectiveScale())
    card:Fill()
    card:Show()
    local id = e.key:sub(1, 1) == "N" and tonumber(e.key:sub(3))
    if card.model.ClearModel then card.model:ClearModel() end
    if id and card.model.SetCreature then
        card.wanted = id
        pcall(card.model.SetCreature, card.model, id)
    end
end

---------------------------------------------------------------- Admin-Liste
local adm
local AROWS = 10
function ns.ToggleAdmin()
    if not ns.IsAdmin() then return ns.Print(L.ADMIN_ONLY) end
    if adm and adm:IsShown() then adm:Hide() return end
    if not adm then
        adm = CreateFrame("Frame", "RateMyAzerothAdmin", UIParent, "BackdropTemplate")
        adm:SetSize(460, 470)
        adm:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        adm:SetFrameStrata("DIALOG")
        adm:EnableMouse(true)
        adm:EnableMouseWheel(true)
        Panel(adm, 0.07, 0.05, 0.03, 1, 0.9, 0.35, 0.25)
        tinsert(UISpecialFrames, "RateMyAzerothAdmin")
        local t = Text(adm, "GameFontNormalLarge", 380, "CENTER")
        t:SetPoint("TOP", 0, -14)
        t:SetText(L.ADMIN_TITLE)
        adm.info = Text(adm, "GameFontHighlightSmall", 420, "CENTER")
        adm.info:SetPoint("TOP", 0, -40)
        local close = CreateFrame("Button", nil, adm, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -2, -2)
        close:SetScript("OnClick", function() adm:Hide() end)
        adm.offset, adm.rows = 0, {}
        for i = 1, AROWS do
            local b = Btn(adm, 420, 30, "", function(self)
                ns.Moderate(self.id, ns.db.mod[self.id].s == 1 and 0 or 1)
                adm:Fill()
                ns.Refresh()
            end)
            b:SetPoint("TOP", 0, -72 - (i - 1) * 33)
            adm.rows[i] = b
        end
        adm.copy = Btn(adm, 420, 30, L.ADMIN_EXPORT, function()
            local out = {}
            for id, m in pairs(ns.db.mod) do
                out[#out + 1] = ns.World() .. "~" .. id .. "~" .. m.v .. "~" .. m.s .. "~" .. m.t
            end
            table.sort(out)
            adm:Hide()
            Lay(L.ADMIN_EXPORT, L.REPORT_KEYS, { { L.CLOSE, function() dlg:Hide() end } }, table.concat(out, ";"))
        end)
        adm.copy:SetPoint("BOTTOM", 0, 16)
        adm:SetScript("OnMouseWheel", function(self, d) self.offset = self.offset - d; self:Fill() end)
        function adm:Fill()
            local l = {}
            for id, m in pairs(ns.db.mod) do l[#l + 1] = { id, m } end
            table.sort(l, function(a, b) if a[2].t ~= b[2].t then return a[2].t > b[2].t end return a[1] < b[1] end)
            self.offset = math.max(0, math.min(self.offset, #l - AROWS))
            self.info:SetText(#l == 0 and L.ADMIN_EMPTY or L.ADMIN_HINT)
            self.copy:SetShown(#l > 0)
            for i, b in ipairs(self.rows) do
                local e = l[i + self.offset]
                b:SetShown(e ~= nil)
                if e then
                    b.id = e[1]
                    local kind, x, y = strsplit("~", e[1])
                    local what = kind == "A" and L.ADMIN_BANNED:format(x) or L.ADMIN_REMOVED:format(e[2].n or x, y)
                    b.label:SetText((e[2].s == 1 and "|cffff7060" or "|cff80c080" .. L.ADMIN_FREE .. " ") .. ns.Cut(what, 60) .. "|r")
                end
            end
        end
    end
    adm:Fill()
    adm:Show()
end
ns._test2 = function() return dlg, card, adm end
