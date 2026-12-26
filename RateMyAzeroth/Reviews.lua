-- Mitgelieferte Spaß-Rezensionen (NPC schreibt über NPC).
-- NPC-IDs geprüft gegen die Classic- und Forever-Datenbank von Questie.
local _, ns = ...
local B = {}
ns.BUNDLED = B
local function R(id, stars, byDe, byEn, de, en, replyDe, replyEn)
    local k = "N:" .. id
    B[k] = B[k] or {}
    table.insert(B[k], { s = stars, by = { de = byDe, en = byEn }, text = { de = de, en = en },
        reply = replyDe and { de = replyDe, en = replyEn } })
end

-- Berühmte Gegner
R(448, 1, "Stufe-8-Magier", "Level 8 mage", "Unfreundlicher Empfang. Wollte nur nach dem Weg fragen.", "Unfriendly welcome. I only asked for directions.", "Sie haben einen Feuerball nach mir geworfen.", "You threw a fireball at me.")
R(448, 5, "Geistheilerin", "Spirit healer", "Bringt mir seit Jahren zuverlässig neue Kundschaft.", "Has reliably sent me new customers for years.")
R(330, 2, "Bauer aus Elwynn", "Elwynn farmer", "Frisst meine Ernte und besteht auf ihren Titel.", "Eats my crops and insists on her title.", "Oink.", "Oink.")
R(327, 3, "Koboldnachbar", "Kobold neighbor", "Hat Goldzahn, aber zahlt nie die Kerzen.", "Has a gold tooth but never pays for the candles.")
R(6, 4, "Kerzenhändler", "Candle merchant", "Bester Kunde. Sehr besitzergreifend.", "Best customer. Very possessive.", "Nicht nehmen Kerze!", "No take candle!")
R(412, 1, "Nachtwächter", "Night watchman", "Läuft nachts laut über die Straße. Näht schlecht.", "Stomps down the road at night. Poor stitching.", "Kleiner wollte spielen.", "Stitches wanted to play.")
R(522, 1, "Friedhofsbesucher", "Graveyard visitor", "Wollte Blumen bringen. Brauchte dann selbst welche.", "Came to bring flowers. Ended up needing some.")
R(639, 4, "Defias-Lehrling", "Defias apprentice", "Eigenes Schiff in einer Höhle! Ausfahrt nicht durchdacht.", "Own ship inside a cave! Exit not thought through.", "Das ist Kunst.", "It is art.")
R(2529, 1, "Verlassener, Stufe 12", "Forsaken, level 12", "Stand plötzlich hinter mir. Und dann auf mir.", "Suddenly stood behind me. Then on me.")
R(644, 3, "Minenarbeiter", "Miner", "Strenger Chef, aber bewacht die Tür sehr gewissenhaft.", "Strict boss, but guards that door with great care.")
R(3975, 2, "Klosterbruder", "Monastery brother", "Dreht sich im Kreis und schreit. Beim Frühstück.", "Spins around shouting. At breakfast.")
R(4275, 2, "Schreiner", "Carpenter", "Teleportiert sich, statt die Treppe zu reparieren.", "Teleports around instead of fixing the stairs.")
R(3654, 2, "Fischer", "Fisherman", "Hat den Teich verschlungen. Und den Steg.", "Devoured the pond. And the pier.", "Mrglglgl.", "Mrglglgl.")
R(6584, 1, "Reisegruppe Un'Goro", "Un'Goro tour group", "Man hört ihn nicht kommen. Wie geht das?", "You never hear him coming. How is that possible?")
R(11502, 2, "Brandschutzbeauftragter", "Fire safety officer", "Keine Notausgänge, überall Lava. Durchgefallen.", "No emergency exits, lava everywhere. Failed.", "Zu früh! Ihr habt mich zu früh bewertet!", "Too soon! You have rated me too soon!")
R(11502, 5, "Heizungsbauer", "Heating engineer", "Hervorragende Fußbodenheizung.", "Outstanding underfloor heating.")
R(10184, 3, "Schlachtzugsleiter", "Raid leader", "Schöne Höhle, zu viele Kinder. Eier bitte nicht anfassen.", "Nice cave, too many kids. Please do not touch the eggs.")
R(3475, 5, "Orc-Jäger", "Orc hunter", "Schönes weißes Fell. Mein Begleiter ist eifersüchtig.", "Beautiful white fur. My pet is jealous.")
R(3098, 2, "Orc, erster Arbeitstag", "Orc, first day at work", "Ich habe zehn getötet. Es waren danach noch zehn da.", "I killed ten. Afterwards there were still ten.", "Meine Familie liest hier mit.", "My family can read this.")
R(3242, 1, "Questsammler", "Quest collector", "Vier Beine, keine Hufe dabei. Wie läuft er?", "Four legs, no hooves on him. How does he walk?")
R(3244, 3, "Koch aus dem Brachland", "Barrens cook", "Rennt viel, schmeckt trotzdem wie Hühnchen.", "Runs a lot, still tastes like chicken.")
R(3425, 2, "Wanderer", "Hiker", "Schleicht sich an. Streicheln nicht erlaubt.", "Sneaks up on you. No petting allowed.")

-- Horde
R(4949, 5, "Orc-Jäger", "Orc hunter", "Guter Kriegshäuptling. Der Stuhl sieht unbequem aus.", "Good Warchief. The chair looks uncomfortable.", "Er ist unbequem.", "It is.")
R(3057, 5, "Tauren auf dem Aufzug", "Tauren on the lift", "Weise und freundlich. Nur der Aufzug braucht ein Geländer.", "Wise and kind. But that lift needs a railing.")
R(10181, 3, "Verlassener", "Forsaken", "Klare Ansagen, kühle Atmosphäre. Hat mich wiederbelebt, ohne zu fragen.", "Clear instructions, chilly atmosphere. Raised me without asking.")
R(10540, 5, "Troll-Hexendoktor", "Troll witch doctor", "Sehr entspannt, Mann. Tolle Frisur.", "Very relaxed, mon. Great hair.")
R(2425, 2, "Besorgter Bürger", "Concerned citizen", "Wirkt nicht ganz ehrlich. Kann es nicht beweisen.", "Does not seem entirely honest. Cannot prove it.", "Eine haltlose Unterstellung.", "A baseless accusation.")
R(14720, 5, "Junger Krieger", "Young warrior", "Hat mich angesehen. Ich bin jetzt zwei Stufen höher.", "He looked at me. I am two levels higher now.")
R(3432, 4, "Halbes Brachland", "Half the Barrens", "Fragt jeden nach seiner Frau. Bitte im Chat nachlesen.", "Asks everyone about his wife. Please check the chat.", "Habt Ihr sie gesehen?", "Have you seen her?")
R(6466, 5, "Schurke, Stufe 14", "Rogue, level 14", "Steht nach jedem Schlag wieder auf. Großes Vorbild.", "Gets back up after every hit. A true role model.", "Bitte hört auf.", "Please stop.")
R(3310, 4, "Vielflieger", "Frequent flyer", "Pünktlicher Abflug. Kein Bordessen, kein Film.", "Departs on time. No meals, no movie.", "Der Windreiter ist der Film.", "The wind rider is the movie.")
R(6929, 4, "Müder Peon", "Tired peon", "Gutes Bett in Orgrimmar. Ab und zu greift draußen jemand an.", "Good bed in Orgrimmar. Someone attacks outside now and then.")
R(6928, 4, "Reisender Troll", "Traveling troll", "Ehrliches Gasthaus. Wände aus Stacheln, das ist Geschmackssache.", "Honest inn. Spiked walls are a matter of taste.")
R(3934, 4, "Händler aus Ratschet", "Ratchet trader", "Zentrale Lage. Gäste reden nur über Mankriks Frau.", "Central location. Guests only talk about Mankrik's wife.")
R(6746, 5, "Reisende Druidin", "Traveling druid", "Ruhige Höhenlage. Nachts nicht schlafwandeln!", "Quiet, high up. Do not sleepwalk!")
R(6747, 5, "Junger Tauren", "Young tauren", "Es riecht nach Heu und Heimat.", "Smells of hay and home.")

-- Allianz
R(1748, 4, "Hofbeamter", "Court official", "Sehr laute Begrüßung. Rüstung blendet.", "Very loud greeting. The armor is blinding.")
R(2784, 5, "Zwergischer Braumeister", "Dwarven brewmaster", "Zimmer direkt neben der Großen Schmiede. Schön warm.", "Room right next to the Great Forge. Nice and warm.")
R(7999, 4, "Nachtelf ohne Uhr", "Night elf without a clock", "Wunderschön hier. Es ist nur immer Abend.", "Beautiful here. It is just always evening.")
R(7937, 3, "Versicherungsgoblin", "Insurance goblin", "Genial, aber wir versichern hier nichts mehr.", "Brilliant, but we no longer insure anything here.")
R(1402, 3, "Passant", "Passer-by", "Braucht dringend einen Kupferling. Immer. Seit Jahren.", "Urgently needs a copper. Always. For years.", "Nur einen einzigen!", "Just a single one!")
R(295, 5, "Goldhain-Stammgast", "Goldshire regular", "Gemütlich. Im Obergeschoss lieber anklopfen.", "Cozy. Better knock before going upstairs.")
R(6740, 4, "Händler im Handelsdistrikt", "Trade District merchant", "Gute Lage, dünne Wände, viele Marktschreier.", "Good location, thin walls, many people shouting offers.")
R(5111, 5, "Zwerg", "Dwarf", "Das Bier ist gut. Mehr habe ich nicht geprüft.", "The beer is good. I did not check anything else.")
R(68, 4, "Tourist", "Tourist", "Kennt jeden Weg. Wurde beim Fragen trotzdem streng angeschaut.", "Knows every street. Still gave me a stern look for asking.")

-- Neutral
R(14508, 4, "Arenakämpfer", "Arena fighter", "Verschenkt Schätze und lässt uns dann allein. Sehr unterhaltsam.", "Gives away treasure and leaves us to it. Very entertaining.", "Arrr, möge das Blutvergießen beginnen!", "Arrr, let the bloodshed begin!")

-- Gebiet (AreaID) und Namen der NPCs oben, aus der Questie-Datenbank für Forever
ns.NPC = {
    [6] = { 12, "Koboldgezücht", "Kobold Vermin" },
    [68] = { 1519, "Stadtwache von Stormwind", "Stormwind City Guard" },
    [295] = { 12, "Gastwirt Farley", "Innkeeper Farley" },
    [327] = { 12, "Goldzahn", "Goldtooth" },
    [330] = { 12, "Prinzessin", "Princess" },
    [412] = { 10, "Kleiner", "Stitches" },
    [448] = { 12, "Hogger", "Hogger" },
    [522] = { 10, "Mor'Ladim", "Mor'Ladim" },
    [639] = { 1581, "Edwin van Cleef", "Edwin VanCleef" },
    [644] = { 1581, "Rhahk'Zor", "Rhahk'Zor" },
    [1402] = { 1519, "Topper McNabb", "Topper McNabb" },
    [1748] = { 1519, "Hochlord Bolvar Fordragon", "Highlord Bolvar Fordragon" },
    [2425] = { 1497, "Varimathras", "Varimathras" },
    [2529] = { 130, "Sohn von Arugal", "Son of Arugal" },
    [2784] = { 1537, "König Magni Bronzebeard", "King Magni Bronzebeard" },
    [3057] = { 1638, "Cairne Bloodhoof", "Cairne Bloodhoof" },
    [3098] = { 14, "Scheckiger Eber", "Mottled Boar" },
    [3242] = { 17, "Zhevra-Läufer", "Zhevra Runner" },
    [3244] = { 17, "Großer Ebenenschreiter", "Greater Plainstrider" },
    [3310] = { 1637, "Doras", "Doras" },
    [3425] = { 17, "Savannenstreuner", "Savannah Prowler" },
    [3432] = { 17, "Mankrik", "Mankrik" },
    [3475] = { 17, "Echeyakee", "Echeyakee" },
    [3654] = { 718, "Mutanus der Verschlinger", "Mutanus the Devourer" },
    [3934] = { 17, "Gastwirt Boorand Plainswind", "Innkeeper Boorand Plainswind" },
    [3975] = { 796, "Herod", "Herod" },
    [4275] = { 209, "Erzmagier Arugal", "Archmage Arugal" },
    [4949] = { 1637, "Thrall", "Thrall" },
    [5111] = { 1537, "Gastwirt Firebrew", "Innkeeper Firebrew" },
    [6466] = { 1637, "Gamon", "Gamon" },
    [6584] = { 490, "König Mosh", "King Mosh" },
    [6740] = { 1519, "Gastwirtin Allison", "Innkeeper Allison" },
    [6746] = { 1638, "Gastwirtin Pala", "Innkeeper Pala" },
    [6747] = { 215, "Gastwirt Kauth", "Innkeeper Kauth" },
    [6928] = { 14, "Gastwirt Grosk", "Innkeeper Grosk" },
    [6929] = { 1637, "Gastwirtin Gryshka", "Innkeeper Gryshka" },
    [7937] = { 1537, "Hochtüftler Mekkatorque", "High Tinker Mekkatorque" },
    [7999] = { 1657, "Tyrande Whisperwind", "Tyrande Whisperwind" },
    [10181] = { 1497, "Fürstin Sylvanas Windrunner", "Lady Sylvanas Windrunner" },
    [10184] = { 2159, "Onyxia", "Onyxia" },
    [10540] = { 1637, "Vol'jin", "Vol'jin" },
    [11502] = { 2717, "Ragnaros", "Ragnaros" },
    [14508] = { 33, "Short John Mithril", "Short John Mithril" },
    [14720] = { 1637, "Hochfürst Saurfang", "High Overlord Saurfang" },
}

-- Freundliche NPCs der Liste oben, alle anderen sind Gegner
ns.FRIENDLY = {}
for _, id in ipairs({ 4949, 3057, 10181, 10540, 2425, 14720, 3432, 6466, 3310, 6929, 6928, 3934, 6746, 6747,
    1748, 2784, 7999, 7937, 1402, 295, 6740, 5111, 68, 14508 }) do ns.FRIENDLY[id] = true end
