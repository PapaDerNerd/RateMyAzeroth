-- Wortfilter für eigene Texte. Neue Wörter einfach unten ergänzen
-- (klein geschrieben, ä=a ö=o ü=u ß=ss).
local _, ns = ...

ns.MAX_TEXT = 160
-- Womit unangemessene Wörter ersetzt werden. Dasselbe Wort ergibt immer denselben Ersatz.
ns.CENSOR = {
    de = { "*Mrglglgl*", "*Goblinfluch*", "*Murloc-Geräusche*", "*unverständliches Orkisch*", "*von Thrall zensiert*", "*Kodorülpser*", "*Koboldgemurmel*" },
    en = { "*Mrglglgl*", "*goblin curse*", "*murloc noises*", "*unintelligible Orcish*", "*censored by Thrall*", "*kodo burp*", "*kobold mumbling*" },
}

-- Wird auch als Teil eines längeren Wortes gefunden
local PART = { "fuck", "scheiss", "scheisse", "arschloch", "arschlocher", "hurensohn", "hurensohne", "wichser", "fotze",
    "missgeburt", "asshole", "dickhead", "cocksucker", "bullshit", "nigger", "nigga", "faggot", "schwuchtel",
    "hitler", "vergewaltig", "porno", "bitch" }
-- Nur als ganzes Wort, sonst träfe es Harmloses (Barsch, Mongolei, Schlamperei ...)
local WHOLE = {}
for w in ([[arsch arsche arschen fick ficken fickt ficker gefickt wichsen wixer wixxer nutte nutten hure huren
    schlampe schlampen spast spasti spasten mongo mongos kanake kanaken neger negern penis pimmel titten
    shit shitty cunt cunts slut sluts whore whores retard retards retarded rape raped rapist tranny kike chink
    pussy tits porn kys nazi nazis]]):gmatch("%S+") do WHOLE[w] = true end

local UMLAUT = { ["ä"] = "a", ["Ä"] = "a", ["ö"] = "o", ["Ö"] = "o", ["ü"] = "u", ["Ü"] = "u", ["ß"] = "ss", ["ẞ"] = "ss" }
local LEET = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["@"] = "a", ["$"] = "s", ["!"] = "i" }

local function Normal(word)
    for from, to in pairs(UMLAUT) do word = word:gsub(from, to) end
    return (word:lower():gsub("[013457@$!]", LEET):gsub("[^a-z]", ""))
end

local function Squeeze(w, keep)
    -- Ab drei gleichen Buchstaben in Folge auf "keep" Stück kürzen
    local out, i = "", 1
    while i <= #w do
        local c, j = w:sub(i, i), i
        while w:sub(j + 1, j + 1) == c do j = j + 1 end
        local n = j - i + 1
        out = out .. c:rep(n >= 3 and keep or n)
        i = j + 1
    end
    return out
end

local function Hit(w)
    if WHOLE[w] then return true end
    for _, p in ipairs(PART) do if w:find(p, 1, true) then return true end end
    return false
end

local function IsBad(word)
    local w = Normal(word)
    return #w > 2 and (Hit(w) or Hit(Squeeze(w, 1)) or Hit(Squeeze(w, 2)))
end

local function Censored(word)
    local sum, list = 0, ns.CENSOR[ns.lang]
    for i = 1, #word do sum = sum + word:byte(i) * i end
    return list[sum % #list + 1]
end

-- Entfernt Steuerzeichen, Zeilenumbrüche und WoW-Farbcodes/Links
function ns.Clean(text)
    text = (text or ""):gsub("\194\160", " "):gsub("[|^]", ""):gsub("%c", " "):gsub("%s+", " ")
    return (text:match("^%s*(.-)%s*$"))
end

function ns.Filter(text)
    text = ns.Clean(text)
    local words, out, i = {}, {}, 1
    for w in text:gmatch("%S+") do words[#words + 1] = w end
    while i <= #words do
        -- Einzeln getippte Buchstaben zusammenfassen: "f u c k"
        local j = i
        while words[j] and #Normal(words[j]) == 1 and #words[j] <= 2 do j = j + 1 end
        if j - i >= 4 and IsBad(table.concat(words, "", i, j - 1)) then
            out[#out + 1] = Censored(Normal(table.concat(words, "", i, j - 1)))
            i = j
        else
            local w = words[i]
            local pre, core, post = w:match("^([%(%[\"'%.,:;%-]*)(.-)([%)%]\"'%.,:;%?!%-]*)$")
            if IsBad(core) then w = pre .. Censored(Normal(core)) .. post end
            out[#out + 1] = w
            i = i + 1
        end
    end
    return table.concat(out, " ")
end

-- Kürzt auf eine Byte-Länge, ohne Umlaute zu zerschneiden
function ns.Cut(text, max)
    if #text <= max then return text end
    local n = max - 3
    while n > 0 and text:byte(n + 1) >= 128 and text:byte(n + 1) < 192 do n = n - 1 end
    return text:sub(1, n) .. "..."
end
