-- Rate My Azeroth - Fenster, Bewerten-Knopf und Nachfrage nach dem Tod
local _, ns = ...
local L = ns.L
local W, H, PAD = 440, 560, 18
local FOOT = 20 -- Statuszeile unter den Seiten
local GOLD = { 1, 0.82, 0 }
local FLAT = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }

local function Panel(f, r, g, b, a, er, eg, eb)
    f:SetBackdrop(FLAT)
    f:SetBackdropColor(r, g, b, a)
    f:SetBackdropBorderColor(er or 0.35, eg or 0.28, eb or 0.15, 1)
end

local function Text(parent, font, width, justify)
    local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    if width then t:SetWidth(width) end
    t:SetJustifyH(justify or "LEFT")
    return t
end

local function Btn(parent, w, h, label, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    Panel(b, 0.16, 0.12, 0.07, 1, 0.6, 0.48, 0.2)
    b.label = Text(b, "GameFontNormal", nil, "CENTER")
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    b:SetScript("OnEnter", function(s) s:SetBackdropColor(0.3, 0.22, 0.1, 1) end)
    b:SetScript("OnLeave", function(s) s:SetBackdropColor(0.16, 0.12, 0.07, 1) end)
    b:SetScript("OnClick", onClick)
    return b
end

ns.ui = { Panel = Panel, Text = Text, Btn = Btn } -- für Dialogs.lua

-- Fünf anklickbare Sterne
local function StarRow(parent, size, onPick)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(size * 5 + 16, size)
    row.value, row.stars = 0, {}
    function row:Paint(v)
        for i, s in ipairs(self.stars) do
            s.tex:SetTexture(ns.MEDIA .. (i <= v and "star_full" or "star_empty"))
        end
    end
    function row:Set(v) self.value = v; self:Paint(v) end
    for i = 1, 5 do
        local s = CreateFrame("Button", nil, row)
        s:SetSize(size, size)
        s:SetPoint("LEFT", (i - 1) * (size + 4), 0)
        s.tex = s:CreateTexture(nil, "ARTWORK")
        s.tex:SetAllPoints()
        s:SetScript("OnEnter", function() row:Paint(i) end)
        s:SetScript("OnLeave", function() row:Paint(row.value) end)
        s:SetScript("OnClick", function() row:Set(i); onPick(i) end)
        row.stars[i] = s
    end
    row:Set(0)
    return row
end

local function Movable(f, key, button)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag(button)
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint(1)
        ns.db.pos[key] = { p, rp, x, y }
    end)
end

local function Place(f, key, p, rp, x, y)
    local s = ns.db.pos[key]
    f:ClearAllPoints()
    if s then f:SetPoint(s[1], UIParent, s[2], s[3], s[4]) else f:SetPoint(p, UIParent, rp, x, y) end
end

local main, pages, tabs = nil, {}, {}
local subject, draft

---------------------------------------------------------------- Karten (Seiten Rezensionen und Top)
local function Thumb(card, up, x)
    local b = CreateFrame("Button", nil, card)
    b:SetSize(52, 20)
    b:SetPoint("BOTTOMLEFT", x, 6)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetSize(16, 16)
    b.tex:SetPoint("LEFT", 0, 0)
    b.tex:SetTexture(ns.MEDIA .. (up and "thumb_up" or "thumb_down"))
    b.count = Text(b, "GameFontHighlightSmall")
    b.count:SetPoint("LEFT", 21, 0)
    function b:Fill(e)
        local on = e.my == (up and 1 or -1)
        self.color = on and (up and { 0.3, 0.9, 0.3 } or { 0.95, 0.35, 0.3 }) or { 0.6, 0.56, 0.45 }
        self.tex:SetVertexColor(unpack(self.color))
        self.count:SetText(tostring(up and e.up or e.down))
    end
    b:SetScript("OnEnter", function(self) if not card.entry.mine then self.tex:SetVertexColor(1, 0.82, 0) end end)
    b:SetScript("OnLeave", function(self) self.tex:SetVertexColor(unpack(self.color)) end)
    b:SetScript("OnClick", function()
        if card.entry.mine then return end
        ns.Vote(card.entry.rid, up and 1 or -1)
        ns.Refresh()
    end)
    return b
end

local function MakeCard(parent)
    local c = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Panel(c, 0.10, 0.08, 0.05, 0.95)
    local iw = W - 2 * PAD - 20
    c.by = Text(c, "GameFontNormal", iw - 90)
    c.by:SetPoint("TOPLEFT", 10, -9)
    c.by:SetWordWrap(false)
    c.stars = Text(c, "GameFontHighlight", 90, "RIGHT")
    c.stars:SetPoint("TOPRIGHT", -10, -8)
    c.text = Text(c, "GameFontHighlight", iw)
    c.text:SetPoint("TOPLEFT", c.by, "BOTTOMLEFT", 0, -6)
    c.reply = Text(c, "GameFontHighlightSmall", iw - 14)
    c.reply:SetPoint("TOPLEFT", c.text, "BOTTOMLEFT", 14, -7)
    c.reply:SetTextColor(0.75, 0.72, 0.62)
    c.up = Thumb(c, true, 10)
    c.down = Thumb(c, false, 66)
    c.foot = Text(c, "GameFontDisableSmall", 170)
    c.foot:SetPoint("BOTTOMLEFT", 126, 10)
    c.foot:SetWordWrap(false)
    c.more = CreateFrame("Button", nil, c)
    c.more:SetSize(76, 20)
    c.more:SetPoint("BOTTOMRIGHT", -10, 6)
    c.more.t = Text(c.more, "GameFontNormalSmall", 76, "RIGHT")
    c.more.t:SetPoint("RIGHT", 0, 0)
    c.more.t:SetText(L.MORE)
    c.more:SetScript("OnClick", function() ns.OpenMore(c.entry, ns.SubjectName(c.entry.key, c.entry.r)) end)
    c:SetScript("OnClick", function(self) if self.open then ns.OpenRead(self.open) end end)
    return c
end

local function FillCard(c, e, head, reply, foot)
    c.entry = e
    c:SetWidth(W - 2 * PAD)
    c.by:SetText(head)
    c.stars:SetText(ns.Stars(e.s, 14))
    c.text:SetText(ns.EntryText(e))
    c.reply:SetText(reply and ("|cffffd100" .. L.OWNER .. ":|r " .. reply) or "")
    c.foot:SetText(foot or "")
    c.up:Fill(e)
    c.down:Fill(e)
    c:SetHeight(9 + c.by:GetStringHeight() + 6 + c.text:GetStringHeight() + (reply and (7 + c.reply:GetStringHeight()) or 0) + 32)
end

-- Zeigt ab p.offset so viele Karten, wie bis "bottom" passen
local function LayoutCards(p, list, top, bottom, fill)
    p.count = #list
    p.offset = math.max(0, math.min(p.offset, #list - 1))
    local y, last = top, p.offset
    for i, c in ipairs(p.cards) do
        local e = list[p.offset + i]
        c:Hide()
        if e and last == p.offset + i - 1 then
            fill(c, e, p.offset + i)
            if y + c:GetHeight() <= bottom or i == 1 then
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", 0, -y)
                c:Show()
                y, last = y + c:GetHeight() + 7, last + 1
            end
        end
    end
    p.last = last
    local more = p.offset > 0 or last < #list
    p.scroll:SetText(more and L.SCROLL:format(p.offset + 1, last, #list) or "")
end

local function CardPage(p, n)
    p.offset, p.last, p.count, p.cards = 0, 0, 0, {}
    for i = 1, n do p.cards[i] = MakeCard(p) end
    p.scroll = Text(p, "GameFontDisableSmall", W - 2 * PAD, "CENTER")
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function(self, d)
        if d < 0 and self.last >= self.count then return end
        self.offset = math.max(0, self.offset - d)
        self:Update()
    end)
end

---------------------------------------------------------------- Seite: Rezensionen
local function BuildRead(p)
    p.title = Text(p, "GameFontNormalLarge", W - 2 * PAD, "CENTER")
    p.title:SetPoint("TOP", 0, -2)
    p.avg = Text(p, "GameFontHighlight", W - 2 * PAD, "CENTER")
    p.avg:SetPoint("TOP", p.title, "BOTTOM", 0, -5)
    p.empty = Text(p, "GameFontDisable", W - 2 * PAD, "CENTER")
    CardPage(p, 6)
    p.scroll:SetPoint("TOP", 0, -46)
    p.write = Btn(p, 196, 28, L.WRITE, function() ns.OpenWrite(subject) end)
    p.write:SetPoint("BOTTOMLEFT", 0, 0)
    p.zone = Btn(p, 196, 28, L.RATE_ZONE, function() ns.OpenZone() end)
    p.zone:SetPoint("BOTTOMRIGHT", 0, 0)
    p.share = Btn(p, 196, 24, L.SHARE, function()
        local open = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
        if subject and open then open(ns.ShareText(subject.key)) end
    end)
    p.share:SetPoint("BOTTOMLEFT", 0, 34)
    p.delete = Btn(p, 196, 24, L.DELETE, function()
        ns.Delete(subject.key)
        ns.Refresh()
    end)
    p.delete:SetPoint("BOTTOMRIGHT", 0, 34)

    function p:Update()
        for _, c in ipairs(self.cards) do c:Hide() end
        local mine = subject and ns.db.reviews[subject.key]
        self.write:SetShown(subject ~= nil)
        self.share:SetShown(mine ~= nil)
        self.delete:SetShown(mine ~= nil)
        self.title:SetText(subject and subject.name or "Rate My Azeroth")
        self.avg:SetText("")
        self.empty:SetText("")
        self.scroll:SetText("")
        self.empty:ClearAllPoints()
        if not subject then
            -- Startseite: Rezension des Tages
            local e = ns.Daily()
            self.empty:SetPoint("BOTTOM", 0, 56)
            self.empty:SetText(L.NO_TARGET)
            self.count, self.last = 0, 0
            if not e then return end
            self.title:SetText(L.DAILY)
            LayoutCards(self, { e }, 34, H - 82 - PAD - 100, function(c)
                local name = ns.SubjectName(e.key, e.r)
                c.open = { key = e.key, name = name, z = e.r.z, ctx = ns.EntryCtx(e) }
                FillCard(c, e, name, ns.EntryReply(e), L.BY:format(ns.EntryBy(e)) .. (e.bundled and " (" .. L.JOKE .. ")" or ""))
            end)
            return
        end
        self.empty:SetPoint("TOP", 0, -120)
        self.write.label:SetText(mine and L.EDIT or L.WRITE)
        local list = ns.List(subject.key)
        if #list == 0 then self.empty:SetText(L.NO_REVIEWS) return end
        local avg, n, joke = ns.Average(subject.key)
        self.avg:SetText(ns.Stars(avg, 18) .. "  " .. ns.AvgText(avg, n, joke))
        LayoutCards(self, list, 64, H - 82 - PAD - (mine and 64 or 34), function(c, e)
            c.open = nil
            local day = e.t > 0 and (" |cff888888" .. date("%d.%m.%Y", e.t) .. "|r") or ""
            FillCard(c, e, ns.EntryBy(e) .. day, ns.EntryReply(e), e.bundled and L.JOKE or e.mine and ns.ReviewRemoved(e.key, e.uid, e.r.v) and L.REMOVED or nil)
        end)
    end
end

---------------------------------------------------------------- Seite: Top
local ZROWS = 12
local function BuildTop(p)
    CardPage(p, 6)
    p.pick = Btn(p, W - 2 * PAD, 28, "", function() p.choosing = not p.choosing; p.zoffset = 0; p:Update() end)
    p.pick:SetPoint("TOP", 0, 0)
    p.scroll:SetPoint("BOTTOM", 0, 0)
    p.empty = Text(p, "GameFontDisable", W - 2 * PAD, "CENTER")
    p.empty:SetPoint("TOP", 0, -150)
    p.zoffset, p.zrows = 0, {}
    for i = 1, ZROWS do
        local b = Btn(p, W - 2 * PAD, 30, "", function(self)
            p.zone, p.choosing, p.offset = self.zone, false, 0
            p:Update()
        end)
        b:SetPoint("TOP", 0, -36 - (i - 1) * 33)
        p.zrows[i] = b
    end
    local cards = p:GetScript("OnMouseWheel")
    p:SetScript("OnMouseWheel", function(self, d)
        if not self.choosing then return cards(self, d) end
        self.zoffset = self.zoffset - d
        self:Update()
    end)

    -- Beim Öffnen: aktuelles Gebiet, falls es dort etwas gibt
    function p:Reset()
        local z = ns.SubjectFromZone()
        self.zone = z and ns.TopByZone()[z.name] and z.name or nil
        self.offset, self.choosing = 0, false
    end

    function p:Update()
        local zones, all = ns.TopByZone()
        for _, c in ipairs(self.cards) do c:Hide() end
        for _, b in ipairs(self.zrows) do b:Hide() end
        self.empty:SetText("")
        self.scroll:SetText("")
        if self.choosing then
            self.pick.label:SetText(L.PICK_ZONE)
            local names = {}
            for z in pairs(zones) do names[#names + 1] = z end
            table.sort(names)
            table.insert(names, 1, false)
            self.zoffset = math.max(0, math.min(self.zoffset, #names - ZROWS))
            for i, b in ipairs(self.zrows) do
                local z = names[i + self.zoffset]
                if z ~= nil then
                    b.zone = z or nil
                    b.label:SetText((z or L.ALL_ZONES) .. "  |cff888888(" .. #(z and zones[z] or all) .. ")|r")
                    b:Show()
                end
            end
            if #names > ZROWS then self.scroll:SetText(L.SCROLL:format(self.zoffset + 1, self.zoffset + ZROWS, #names)) end
            return
        end
        self.pick.label:SetText(L.ZONE:format(self.zone or L.ALL_ZONES) .. "   |cff888888>|r")
        local list = self.zone and (zones[self.zone] or {}) or all
        if #list == 0 then self.empty:SetText(L.NO_TOP) return end
        LayoutCards(self, list, 36, H - 82 - PAD - 18, function(c, e, rank)
            local name = ns.SubjectName(e.key, e.r)
            c.open = { key = e.key, name = name, z = e.r.z, ctx = ns.EntryCtx(e) }
            FillCard(c, e, "|cffffffff" .. rank .. ".|r " .. name, nil, L.BY:format(ns.EntryBy(e)) .. (e.bundled and " (" .. L.JOKE .. ")" or ""))
        end)
    end
end

---------------------------------------------------------------- Seite: Schreiben
local function BuildWrite(p)
    p.title = Text(p, "GameFontNormalLarge", W - 2 * PAD, "CENTER")
    p.title:SetPoint("TOP", 0, -4)
    p.hint = Text(p, "GameFontHighlight", nil, "CENTER")
    p.hint:SetPoint("TOP", p.title, "BOTTOM", 0, -12)
    p.hint:SetText(L.PICK_STARS)
    p.stars = StarRow(p, 38, function(v)
        draft.s = v
        -- Unpassende Bausteine tauschen, solange der Spieler nicht selbst gewählt hat
        if draft.auto then
            for slot = 1, 3 do
                if not ns.PhraseFits(subject.ctx, slot, draft.p[slot], v) then draft.p[slot] = ns.RandomPhrase(subject.ctx, slot, v) end
            end
        end
        p:Update()
    end)
    p.stars:SetPoint("TOP", p.hint, "BOTTOM", 0, -8)
    local half = (W - 2 * PAD - 8) / 2
    local function Mode(free)
        return function() draft.free = free; ns.db.free = free; p:Update(); if free then p.edit:SetFocus() end end
    end
    p.modeA = Btn(p, half, 24, L.MODE_PHRASES, Mode(false))
    p.modeA:SetPoint("TOPLEFT", 0, -112)
    p.modeB = Btn(p, half, 24, L.MODE_FREE, Mode(true))
    p.modeB:SetPoint("TOPRIGHT", 0, -112)

    -- Eigener Text
    p.free = CreateFrame("Frame", nil, p, "BackdropTemplate")
    p.free:SetSize(W - 2 * PAD, 126)
    p.free:SetPoint("TOPLEFT", 0, -152)
    Panel(p.free, 0.05, 0.04, 0.03, 1)
    p.edit = CreateFrame("EditBox", nil, p.free)
    p.edit:SetPoint("TOPLEFT", 10, -10)
    p.edit:SetPoint("BOTTOMRIGHT", -10, 10)
    p.edit:SetMultiLine(true)
    p.edit:SetAutoFocus(false)
    p.edit:SetFontObject("GameFontHighlight")
    p.edit:SetMaxLetters(ns.MAX_TEXT)
    p.edit:SetScript("OnEscapePressed", p.edit.ClearFocus)
    p.edit:SetScript("OnEnterPressed", p.edit.ClearFocus)
    p.edit:SetScript("OnTextChanged", function(s)
        if draft then draft.x = s:GetText(); p:Refresh() end
    end)
    p.free:EnableMouse(true)
    p.free:SetScript("OnMouseDown", function() p.edit:SetFocus() end)
    p.ghost = Text(p.free, "GameFontDisable")
    p.ghost:SetPoint("TOPLEFT", 10, -10)
    p.ghost:SetText(L.FREE_HINT)
    p.count = Text(p, "GameFontDisableSmall", nil, "RIGHT")
    p.count:SetPoint("TOPRIGHT", 0, -284)

    -- Textbausteine
    p.phrases = CreateFrame("Frame", nil, p)
    p.phrases:SetAllPoints()
    p.rows = {}
    for slot = 1, 3 do
        local y = -148 - (slot - 1) * 54
        local cap = Text(p.phrases, "GameFontNormalSmall")
        cap:SetPoint("TOPLEFT", 0, y)
        cap:SetText(L["SLOT" .. slot])
        local box = CreateFrame("Frame", nil, p.phrases, "BackdropTemplate")
        box:SetSize(W - 2 * PAD - 68, 28)
        box:SetPoint("TOPLEFT", 34, y - 15)
        Panel(box, 0.05, 0.04, 0.03, 1)
        local val = Text(box, "GameFontHighlight", W - 2 * PAD - 78, "CENTER")
        val:SetPoint("CENTER")
        local function Step(d)
            local n = #ns.PHRASES[subject.ctx][slot]
            draft.p[slot] = (draft.p[slot] - 1 + d) % n + 1
            draft.auto = false
            p:Update()
        end
        local l = Btn(p.phrases, 28, 28, "<", function() Step(-1) end)
        l:SetPoint("TOPLEFT", 0, y - 15)
        local r = Btn(p.phrases, 28, 28, ">", function() Step(1) end)
        r:SetPoint("TOPRIGHT", 0, y - 15)
        p.rows[slot] = val
    end
    local cap = Text(p, "GameFontNormalSmall")
    cap:SetPoint("TOPLEFT", 0, -314)
    cap:SetText(L.PREVIEW)
    p.preview = Text(p, "GameFontHighlight", W - 2 * PAD)
    p.preview:SetPoint("TOPLEFT", cap, "BOTTOMLEFT", 0, -6)
    p.publish = Btn(p, 160, 30, L.PUBLISH, function()
        if not p:Ready() then return end
        ns.Save(subject, draft.s, draft.p, draft.free and draft.x or nil)
        ns.Show("read")
    end)
    p.publish:SetPoint("BOTTOMLEFT", 0, 0)
    p.random = Btn(p, 110, 30, L.RANDOM, function()
        for slot = 1, 3 do draft.p[slot] = ns.RandomPhrase(subject.ctx, slot, draft.s) end
        draft.auto = true
        p:Update()
    end)
    p.random:SetPoint("BOTTOM", 28, 0)
    p.cancel = Btn(p, 110, 30, L.CANCEL, function() ns.Show("read") end)
    p.cancel:SetPoint("BOTTOMRIGHT", 0, 0)

    function p:Update()
        if not subject or not draft then return end
        self.title:SetText(subject.name)
        self.stars:Set(draft.s)
        for slot = 1, 3 do
            self.rows[slot]:SetText(ns.PHRASES[subject.ctx][slot][draft.p[slot]][ns.lang])
        end
        self.phrases:SetShown(not draft.free)
        self.free:SetShown(draft.free)
        self.count:SetShown(draft.free)
        self.random:SetShown(not draft.free)
        for b, on in pairs({ [self.modeA] = not draft.free, [self.modeB] = draft.free }) do
            b.label:SetTextColor(on and 1 or 0.6, on and 0.82 or 0.55, on and 0 or 0.45)
        end
        if self.edit:GetText() ~= draft.x then self.edit:SetText(draft.x) end
        self:Refresh()
    end

    function p:Ready()
        return draft.s > 0 and (not draft.free or ns.Clean(draft.x) ~= "")
    end

    -- Nur Vorschau und Zähler, damit das Tippen nicht gestört wird
    function p:Refresh()
        self.preview:SetText(draft.free and ns.Filter(draft.x) or ns.Compose(subject.ctx, draft.p))
        self.ghost:SetShown(draft.x == "")
        self.count:SetText((strlenutf8(draft.x)) .. " / " .. ns.MAX_TEXT)
        self.publish:SetAlpha(self:Ready() and 1 or 0.4)
    end
end

---------------------------------------------------------------- Seite: Meine
local ROWS = 11
local function BuildMine(p)
    p.level = Text(p, "GameFontNormal", W - 2 * PAD, "CENTER")
    p.level:SetPoint("TOP", 0, -4)
    p.next = Text(p, "GameFontHighlightSmall", W - 2 * PAD, "CENTER")
    p.next:SetPoint("TOP", p.level, "BOTTOM", 0, -6)
    p.empty = Text(p, "GameFontDisable", W - 2 * PAD, "CENTER")
    p.empty:SetPoint("TOP", 0, -150)
    p.offset, p.rows = 0, {}
    for i = 1, ROWS do
        local b = CreateFrame("Button", nil, p, "BackdropTemplate")
        b:SetSize(W - 2 * PAD, 30)
        b:SetPoint("TOPLEFT", 0, -48 - (i - 1) * 33)
        Panel(b, 0.10, 0.08, 0.05, 0.95)
        b.name = Text(b, "GameFontHighlight", W - 2 * PAD - 120)
        b.name:SetPoint("LEFT", 10, 0)
        b.name:SetWordWrap(false)
        b.stars = Text(b, "GameFontHighlight", 90, "RIGHT")
        b.stars:SetPoint("RIGHT", -10, 0)
        b:SetScript("OnClick", function(s) ns.OpenRead(s.subject) end)
        p.rows[i] = b
    end
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function(self, d) self.offset = self.offset - d; self:Update() end)

    function p:Update()
        local list = {}
        for key, r in pairs(ns.db.reviews) do list[#list + 1] = { key = key, r = r } end
        table.sort(list, function(a, b)
            if a.r.t ~= b.r.t then return a.r.t > b.r.t end
            return a.key < b.key
        end)
        local lvl, title, missing = ns.Level(#list)
        self.level:SetText(L.LEVEL:format(lvl, title))
        self.next:SetText(string.format(#list == 1 and L.ONE or L.MANY, #list) .. "  -  " .. (missing and L.NEXT:format(missing) or L.MAXED) .. "  -  " .. L.THUMBS:format(ns.ThumbsReceived()))
        self.empty:SetText(#list == 0 and L.NO_MINE or "")
        self.offset = math.max(0, math.min(self.offset, #list - ROWS))
        for i, b in ipairs(self.rows) do
            local e = list[i + self.offset]
            b:SetShown(e ~= nil)
            if e then
                b.subject = { key = e.key, name = e.r.n, z = e.r.z, ctx = e.r.c }
                b.name:SetText(e.r.n)
                b.stars:SetText(ns.Stars(e.r.s, 14))
            end
        end
    end
end

---------------------------------------------------------------- Seite: Optionen
local function BuildOptions(p)
    p.checks = {}
    for i, o in ipairs({ { "tooltip", "OPT_TOOLTIP" }, { "button", "OPT_BUTTON" }, { "death", "OPT_DEATH" }, { "bundled", "OPT_NPC" }, { "news", "OPT_NEWS" }, { "sync", "OPT_SYNC" } }) do
        local c = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate")
        c:SetSize(28, 28)
        c:SetPoint("TOPLEFT", 0, -6 - (i - 1) * 34)
        local t = Text(p, "GameFontHighlight", W - 2 * PAD - 40)
        t:SetPoint("LEFT", c, "RIGHT", 8, 0)
        t:SetText(L[o[2]])
        c:SetScript("OnClick", function(s)
            ns.db.options[o[1]] = s:GetChecked() and true or false
            ns.dirty = true
            ns.UpdateTargetButton()
            if o[1] == "sync" then ns.SyncStart() end
            p:Update()
        end)
        p.checks[o[1]] = c
    end
    local h = Text(p, "GameFontDisable", W - 2 * PAD)
    h:SetPoint("TOPLEFT", 0, -296)
    h:SetText(L.HINT)
    p.info = Text(p, "GameFontHighlightSmall", W - 2 * PAD)
    p.info:SetPoint("TOPLEFT", 0, -218)
    p.unhide = Btn(p, W - 2 * PAD, 26, "", function()
        wipe(ns.db.blocked)
        ns.dirty = true
        p:Update()
    end)
    p.unhide:SetPoint("BOTTOMLEFT", 0, 28)
    local bug = Btn(p, W - 2 * PAD, 26, L.BUG, function() ns.OpenBug() end)
    bug:SetPoint("BOTTOMLEFT", 0, 60)
    local v = Text(p, "GameFontDisableSmall")
    v:SetPoint("BOTTOMRIGHT", 0, 0)
    v:SetText("Version " .. ns.VERSION .. "  -  PapaDerNerd")
    function p:Update()
        for k, c in pairs(self.checks) do c:SetChecked(ns.db.options[k]) end
        self.info:SetText(ns.SyncStatus() .. "\n" .. L.SYNC_INFO)
        local n = 0
        for _ in pairs(ns.db.blocked) do n = n + 1 end
        self.unhide:SetShown(n > 0)
        self.unhide.label:SetText(L.UNHIDE:format(n))
    end
end

---------------------------------------------------------------- Hauptfenster
local function Build()
    main = CreateFrame("Frame", "RateMyAzerothFrame", UIParent, "BackdropTemplate")
    main:SetSize(W, H + FOOT)
    main:SetFrameStrata("HIGH")
    main:EnableMouse(true)
    Panel(main, 0.06, 0.05, 0.03, 0.97, 0.7, 0.55, 0.2)
    Movable(main, "main", "LeftButton")
    Place(main, "main", "CENTER", "CENTER", 0, 20)
    main:Hide()
    tinsert(UISpecialFrames, "RateMyAzerothFrame")
    local icon = main:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("TOPLEFT", PAD, -10)
    icon:SetTexture(ns.MEDIA .. "star_full")
    local head = Text(main, "GameFontNormalLarge")
    head:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    head:SetText("Rate My Azeroth")
    local close = CreateFrame("Button", nil, main, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function() main:Hide() end)
    main.status = Text(main, "GameFontHighlightSmall", W - 2 * PAD, "CENTER")
    main.status:SetPoint("BOTTOM", 0, 12)
    main.status:SetWordWrap(false)
    C_Timer.NewTicker(5, function() if main:IsShown() then main.status:SetText(ns.StatusLine()) end end)
    local tw = (W - 2 * PAD - 24) / 4
    for i, t in ipairs({ { "read", L.REVIEW }, { "top", L.TOP }, { "mine", L.MINE }, { "options", L.OPTIONS } }) do
        local b = Btn(main, tw, 26, t[2], function()
            if t[1] == "top" then pages.top:Reset() end
            ns.Show(t[1])
        end)
        b:SetPoint("TOPLEFT", PAD + (i - 1) * (tw + 8), -44)
        tabs[t[1]] = b
    end
    for name, builder in pairs({ read = BuildRead, write = BuildWrite, top = BuildTop, mine = BuildMine, options = BuildOptions }) do
        local p = CreateFrame("Frame", nil, main)
        p:SetPoint("TOPLEFT", PAD, -82)
        p:SetPoint("BOTTOMRIGHT", -PAD, PAD + FOOT)
        p:Hide()
        builder(p)
        pages[name] = p
    end
end

function ns.Show(name)
    if not main then Build() end
    ns.page = name
    for k, p in pairs(pages) do p:SetShown(k == name) end
    for k, b in pairs(tabs) do
        local on = (k == name) or (k == "read" and name == "write")
        b.label:SetTextColor(on and 1 or 0.6, on and 0.82 or 0.55, on and 0 or 0.45)
    end
    pages[name]:Update()
    main.status:SetText(ns.StatusLine())
    main:Show()
    ns.UpdateTargetButton()
end

function ns.Refresh() ns.dirty = true; if main and main:IsShown() then ns.Show(ns.page) end end

-- Neue Daten von anderen: höchstens einmal pro Sekunde neu zeichnen, nie beim Schreiben
local pending
function ns.QueueRefresh()
    if pending then return end
    pending, ns.dirty = true, true
    C_Timer.After(1, function()
        pending = false
        if ns.page ~= "write" then ns.Refresh() end
    end)
end

function ns.OpenRead(s)
    subject = s
    if s then ns.Ask(s.key) end
    if not main then Build() end
    pages.read.offset = 0
    ns.Show("read")
end

function ns.OpenWrite(s, stars)
    if not s then return end
    subject = s
    local old = ns.db.reviews[s.key]
    if old then
        subject.ctx, subject.z = old.c, old.z or subject.z
        draft = { s = stars or old.s, p = { old.p[1], old.p[2], old.p[3] }, free = old.x ~= nil, x = old.x or "" }
    else
        draft = { s = stars or 0, p = {}, auto = true, free = ns.db.free or false, x = "" }
        for slot = 1, 3 do draft.p[slot] = ns.RandomPhrase(s.ctx, slot, draft.s) end
    end
    ns.Show("write")
end

function ns.HideMain() if main then main:Hide() end end

function ns.OpenZone()
    local z = ns.SubjectFromZone()
    if z then ns.OpenRead(z) else ns.Print(L.NO_ZONE) end
end

function ns.Toggle()
    if main and main:IsShown() then main:Hide() return end
    ns.OpenRead(ns.SubjectFromUnit("target")) -- ohne Ziel: Startseite mit der Rezension des Tages
end

---------------------------------------------------------------- Bewerten-Knopf am Ziel
local tb
function ns.UpdateTargetButton()
    local s = ns.db.options.button and not InCombatLockdown() and ns.SubjectFromUnit("target")
    if not s then if tb then tb:Hide() end return end
    if not tb then
        tb = Btn(UIParent, 110, 24, "", function(self, mouse)
            if mouse == "LeftButton" then ns.OpenWrite(self.subject) end
        end)
        tb:SetFrameStrata("MEDIUM")
        Movable(tb, "button", "RightButton")
        Place(tb, "button", "CENTER", "CENTER", 0, -150)
    end
    tb.subject = s
    local mine = ns.db.reviews[s.key]
    tb.label:SetText("|T" .. ns.MEDIA .. "star_full:14:14|t " .. (mine and (mine.s .. "  " .. L.CHANGE) or L.RATE))
    tb:Show()
end

---------------------------------------------------------------- Nachfrage nach dem Tod
local toast
function ns.AskAfterDeath(s, n)
    if not toast then
        toast = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        toast:SetSize(330, 124)
        toast:SetFrameStrata("DIALOG") -- unter dem Fenster "Geist freilassen", aber nie davon verdeckt
        toast:EnableMouse(true)
        Panel(toast, 0.06, 0.05, 0.03, 0.97, 0.7, 0.55, 0.2)
        toast.q = Text(toast, "GameFontHighlight", 306, "CENTER")
        toast.q:SetPoint("TOP", 0, -12)
        toast.stars = StarRow(toast, 28, function(v)
            toast:Hide()
            ns.OpenWrite(toast.subject, v)
        end)
        toast.stars:SetPoint("TOP", 0, -52)
        toast.later = Btn(toast, 90, 22, L.LATER, function() toast:Hide() end)
        toast.later:SetPoint("BOTTOM", 0, 10)
        Movable(toast, "toast", "LeftButton")
        Place(toast, "toast", "TOP", "TOP", 0, -270)
    end
    toast.subject = s
    n = n or 1
    local name = "|cffffd100" .. s.name .. "|r"
    toast.q:SetText(L["DEATH_" .. n] and L["DEATH_" .. n]:format(name) or L.DEATH_N:format(n, name))
    local mine = ns.db.reviews[s.key]
    toast.stars:Set(mine and mine.s or 0)
    toast:Show()
end

function ns.ResetPositions()
    ns.db.pos = {}
    if main then Place(main, "main", "CENTER", "CENTER", 0, 20) end
    if tb then Place(tb, "button", "CENTER", "CENTER", 0, -150) end
    if toast then Place(toast, "toast", "TOP", "TOP", 0, -270) end
    ns.Print(L.RESET)
end
---------------------------------------------------------------- Diagnose
local dbg
function ns.ToggleDebug()
    if dbg and dbg:IsShown() then dbg:Hide() return end
    if not dbg then
        dbg = CreateFrame("Frame", "RateMyAzerothDebug", UIParent, "BackdropTemplate")
        dbg:SetSize(470, 50 + #ns.SyncDebug() * 18)
        dbg:SetFrameStrata("HIGH")
        dbg:EnableMouse(true)
        Panel(dbg, 0.06, 0.05, 0.03, 0.97, 0.7, 0.55, 0.2)
        Movable(dbg, "debug", "LeftButton")
        Place(dbg, "debug", "TOPLEFT", "TOPLEFT", 40, -120)
        tinsert(UISpecialFrames, "RateMyAzerothDebug")
        local t = Text(dbg, "GameFontNormal")
        t:SetPoint("TOPLEFT", 12, -10)
        t:SetText("Rate My Azeroth - Diagnose")
        local close = CreateFrame("Button", nil, dbg, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -2, -2)
        close:SetScript("OnClick", function() dbg:Hide() end)
        dbg.rows = {}
        for i = 1, #ns.SyncDebug() do
            local a, b = Text(dbg, "GameFontHighlightSmall", 230), Text(dbg, "GameFontNormalSmall", 212)
            a:SetPoint("TOPLEFT", 12, -34 - (i - 1) * 18)
            b:SetPoint("TOPLEFT", 246, -34 - (i - 1) * 18)
            b:SetWordWrap(false)
            dbg.rows[i] = { a, b }
        end
        function dbg:Fill()
            for i, e in ipairs(ns.SyncDebug()) do
                self.rows[i][1]:SetText(e[1])
                self.rows[i][2]:SetText(tostring(e[2]))
            end
        end
        C_Timer.NewTicker(1, function() if dbg:IsShown() then dbg:Fill() end end)
    end
    dbg:Fill()
    dbg:Show()
end
ns._test = function() return main, pages, tb, toast, dbg end
