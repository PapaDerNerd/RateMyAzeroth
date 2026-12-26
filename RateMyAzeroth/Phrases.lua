-- Textbausteine. WICHTIG: Reihenfolge nie ändern, nur hinten anfügen!
-- Gespeichert werden die Nummern, damit alte Rezensionen gültig bleiben
-- und später zwischen deutschen und englischen Spielern getauscht werden können.
local _, ns = ...
-- lo/hi: Sterne, zu denen der Baustein beim Zufall passt; side: nur für diese Fraktion
local function T(de, en, lo, hi, side) return { de = de, en = en, lo = lo or 1, hi = hi or 5, side = side } end

local verdict = {
    T("Gerne wieder!", "Would visit again!", 4, 5),
    T("Nie wieder.", "Never again.", 1, 2),
    T("Nur mit fünf Freunden zu empfehlen.", "Only recommended with five friends.", 2, 4),
    T("Preis-Leistung stimmt.", "Good value for money.", 3, 5),
    T("Mein Begleiter war begeistert.", "My pet loved it.", 3, 5),
    T("Ich möchte den Geschäftsführer sprechen.", "I want to speak to the manager.", 1, 2),
    T("Ein Stern Abzug für den Geruch.", "One star off for the smell.", 4, 4),
    T("Für die Horde!", "For the Horde!", 3, 5, "Horde"),
    T("Für die Allianz!", "For the Alliance!", 3, 5, "Alliance"),
    T("Meine Rüstung sieht das anders.", "My armor disagrees.", 2, 4),
    T("Ich warte noch auf die Entschuldigung.", "Still waiting for an apology.", 1, 2),
    T("Null Sterne waren leider nicht möglich.", "Sadly, zero stars was not an option.", 1, 1),
    T("Mein Geist hatte einen langen Heimweg.", "My ghost had a long walk home.", 1, 3),
    T("Volle Punktzahl, volle Taschen.", "Full marks, full bags.", 5, 5),
}

ns.PHRASES = {
    foe = {
        {
            T("Unfreundlicher Empfang.", "Unfriendly welcome.", 1, 3),
            T("Sehr direkter Kundenkontakt.", "Very hands-on customer service."),
            T("Wirkte überrascht, mich zu sehen.", "Seemed surprised to see me."),
            T("Hat sofort Verwandtschaft gerufen.", "Called the relatives at once.", 1, 3),
            T("Kein Wort der Begrüßung.", "Not a single word of greeting.", 1, 3),
            T("Größer als auf den Bildern.", "Bigger than in the pictures."),
            T("Man fühlt sich sofort gejagt.", "You feel hunted right away.", 1, 4),
            T("Stets bemüht.", "Tried their best.", 2, 4),
            T("Sehr aufmerksames Personal.", "Very attentive staff.", 3, 5),
            T("Tolle Zähne.", "Great teeth.", 4, 5),
        },
        {
            T("Ich wurde gefressen.", "I got eaten.", 1, 3),
            T("Ich bin zweimal gestorben.", "I died twice.", 1, 3),
            T("War schneller vorbei als gedacht.", "Was over faster than expected."),
            T("Hatte nur graue Beute dabei.", "Only carried grey loot.", 1, 3),
            T("Ist bei wenig Leben weggelaufen.", "Ran away at low health.", 1, 4),
            T("Der gesuchte Questgegenstand war aus.", "The quest item was out of stock.", 1, 3),
            T("Stand leider schon jemand anders davor.", "Someone else was already in line.", 1, 3),
            T("Kam sofort wieder zurück.", "Came right back again.", 1, 4),
            T("Hat richtig gute Beute fallen lassen.", "Dropped some really good loot.", 4, 5),
            T("Ließ sich problemlos kürschnern.", "Skinning went smoothly.", 3, 5),
            T("Großartiger Kampf, faire Preise.", "Great fight, fair prices.", 4, 5),
        },
        verdict,
    },
    npc = {
        {
            T("Freundliches Personal.", "Friendly staff.", 4, 5),
            T("Personal schaut durch einen hindurch.", "Staff looks right through you.", 1, 3),
            T("Steht seit Jahren am selben Fleck.", "Has stood on the same spot for years."),
            T("Sehr gepflegte Erscheinung.", "Very well groomed.", 3, 5),
            T("Redet immer denselben Satz.", "Always says the same line.", 1, 4),
            T("Hat ein Ausrufezeichen über dem Kopf.", "Has an exclamation mark overhead."),
            T("Macht nie Feierabend.", "Never goes home."),
            T("Kennt meinen Namen, das ist gruselig.", "Knows my name, which is creepy."),
            T("Wirkte von mir genervt.", "Seemed annoyed by me.", 1, 2),
            T("Hat mich ausreden lassen.", "Let me finish my sentence.", 4, 5),
        },
        {
            T("Schickt mich ständig Eber töten.", "Keeps sending me to kill boars.", 1, 3),
            T("Reparatur teurer als die Rüstung.", "Repairs cost more than the armor.", 1, 3),
            T("Zehn Reittiere standen im Weg.", "Ten mounts were in the way.", 1, 3),
            T("Bezahlung in Kupfer, wie damals.", "Pays in copper, like the old days.", 1, 3),
            T("Kauft wirklich jeden Schrott.", "Really buys any junk.", 3, 5),
            T("Schnelle und saubere Abwicklung.", "Quick and clean service.", 4, 5),
            T("Bett gemietet, Boden bekommen.", "Rented a bed, got the floor.", 1, 3),
            T("Hat mir ein Ei verkauft. Warum?", "Sold me an egg. Why?"),
            T("Hat sich sogar verabschiedet.", "Even said goodbye.", 4, 5),
            T("Die Belohnung war tatsächlich grün.", "The reward was actually green.", 4, 5),
        },
        verdict,
    },
    zone = {
        {
            T("Tolle Aussicht.", "Great view.", 3, 5),
            T("Sehr weitläufige Anlage.", "Very spacious grounds."),
            T("Schlechte Verkehrsanbindung.", "Poor transport links.", 1, 3),
            T("Ruhige Lage, wenn man tot ist.", "Quiet location, if you are dead."),
            T("Nachbarschaft könnte netter sein.", "The neighbors could be nicer.", 1, 3),
            T("Man läuft. Und läuft. Und läuft.", "You walk. And walk. And walk.", 1, 3),
            T("Perfekt für Familien mit Schwertern.", "Perfect for families with swords.", 3, 5),
            T("Schöner als im Reiseführer.", "Nicer than in the travel guide.", 4, 5),
            T("Hier möchte man sterben.", "A place to die for.", 3, 5),
        },
        {
            T("Der Friedhof ist gut ausgeschildert.", "The graveyard is well signposted."),
            T("Überall wilde Tiere, keine Leinen.", "Wild animals everywhere, no leashes.", 1, 4),
            T("Der Flugmeister war ein Fußmarsch.", "The flight master was quite a hike.", 1, 3),
            T("Im Chat wird durchgehend gestritten.", "Constant arguing in chat.", 1, 3),
            T("Bin von einer Klippe gefallen.", "Fell off a cliff.", 1, 3),
            T("Alle Kräuter waren schon gepflückt.", "All herbs were already picked.", 1, 3),
            T("Angeln war das Highlight.", "Fishing was the highlight.", 3, 5),
            T("Zu viele Murlocs am Strand.", "Too many murlocs on the beach.", 1, 3),
            T("Sonnenuntergang war inklusive.", "Sunset was included.", 4, 5),
            T("Die Anwohner haben mich verfolgt.", "The locals chased me.", 1, 4),
        },
        verdict,
    },
}

-- Passt der Baustein zu Sternen und Fraktion? (0 Sterne = noch nichts gewählt)
function ns.PhraseFits(ctx, slot, i, stars)
    local e = ns.PHRASES[ctx][slot][i]
    if not e then return false end
    if e.side and e.side ~= ns.Safe((UnitFactionGroup("player"))) then return false end
    return stars == 0 or (stars >= e.lo and stars <= e.hi)
end

function ns.RandomPhrase(ctx, slot, stars)
    local fit = {}
    for i = 1, #ns.PHRASES[ctx][slot] do if ns.PhraseFits(ctx, slot, i, stars) then fit[#fit + 1] = i end end
    return #fit > 0 and fit[math.random(1, #fit)] or 1
end

-- Zufällige Antworten des "Inhabers" auf eigene Rezensionen
ns.REPLIES = {
    low = {
        T("Lügen! Sie kamen mit fünf Freunden.", "Lies! You came with five friends."),
        T("Das tut uns leid. Kommen Sie ruhig noch einmal vorbei. Allein.", "We are sorry. Please do come again. Alone."),
        T("Sie standen uns im Wohnzimmer.", "You were standing in our living room."),
        T("Wir haben Ihre Beschwerde gegessen.", "We have eaten your complaint."),
        T("Bitte wenden Sie sich an den Geistheiler.", "Please contact the spirit healer."),
        T("Ihr Feedback ist uns wichtig. Ihr Überleben nicht.", "Your feedback matters to us. Your survival does not."),
    },
    mid = {
        T("Drei Sterne? Dafür stehe ich hier im Regen?", "Three stars? And I stand in the rain for this?"),
        T("Wir nehmen das zur Kenntnis und ändern nichts.", "Noted. We will change nothing."),
        T("Beim nächsten Mal gibt es weniger Beute.", "There will be less loot next time."),
        T("Mittelmäßig? Haben Sie sich mal beim Kämpfen gesehen?", "Mediocre? Have you seen yourself fight?"),
    },
    high = {
        T("Danke! Bitte erzählen Sie es keinem Schlachtzug.", "Thank you! Please do not tell any raids."),
        T("Endlich jemand mit Geschmack.", "Finally, someone with taste."),
        T("Wir haben geweint. Dann sind wir neu erschienen.", "We cried. Then we respawned."),
        T("Sie dürfen als Letzter gefressen werden.", "You may be eaten last."),
        T("Das hängen wir uns an die Höhlenwand.", "This goes up on the cave wall."),
    },
    zone = {
        T("Danke für Ihren Besuch. Ihre Leiche liegt noch hier.", "Thanks for visiting. Your corpse is still here."),
        T("An der Straße wird seit 20 Jahren gearbeitet.", "We have been working on that road for 20 years."),
        T("Die Wölfe gehören zum Freizeitangebot.", "The wolves are part of the leisure program."),
        T("Die Kurtaxe ist beim nächsten Banditen zu zahlen.", "Tourist tax is payable to the nearest bandit."),
    },
}

-- Antworten freundlicher NPCs (Questgeber, Händler, Wachen ...)
ns.REPLIES_NPC = {
    low = {
        T("Dann holen Sie sich Ihre zehn Wolfspelze doch selbst.", "Then fetch your own ten wolf pelts."),
        T("Sie haben den Questtext nicht gelesen. Geben Sie es zu.", "You did not read the quest text. Admit it."),
        T("Ich stehe hier seit Jahren. Ohne Pause. Ohne Stuhl.", "I have been standing here for years. No break. No chair."),
        T("Ihr Reittier stand die ganze Zeit auf meinem Fuß.", "Your mount stood on my foot the whole time."),
        T("Beschwerden nehme ich nur gegen zwölf Eberleber entgegen.", "I only accept complaints in exchange for twelve boar livers."),
        T("Und wer hat Ihnen damals die Hose geschenkt?", "And who gave you those pants back then?"),
    },
    mid = {
        T("Drei Sterne. So viel wie meine Bezahlung.", "Three stars. About as good as my pay."),
        T("Ich hätte da noch eine Aufgabe für Ihre Einstellung.", "I might have a quest for that attitude."),
        T("Mittelmäßig? Sie haben mich beim Reden weggeklickt!", "Mediocre? You clicked me away while I was talking!"),
        T("Das nächste Ausrufezeichen ist nicht für Sie.", "The next exclamation mark is not for you."),
    },
    high = {
        T("Danke! Bitte töten Sie zur Feier des Tages zehn Eber.", "Thank you! To celebrate, please kill ten boars."),
        T("Endlich jemand, der mich ausreden lässt.", "Finally, someone who lets me finish my sentences."),
        T("Das zeige ich meiner Frau. Sie steht dort drüben, auch seit Jahren.", "I will show this to my wife. She is standing over there, also for years."),
        T("Für Sie gibt es das nächste Mal eine grüne Belohnung.", "Next time there will be a green reward for you."),
        T("Sie sind mein Lieblingsheld. Gleich nach den anderen tausend heute.", "You are my favorite hero. Right after the other thousand today."),
    },
}
ns.REPLIES_NPC.zone = ns.REPLIES.zone
