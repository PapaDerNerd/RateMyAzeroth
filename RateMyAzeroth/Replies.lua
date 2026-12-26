-- Eigene Antworten bekannter NPCs auf Rezensionen von Spielern.
-- low = 1 bis 2 Sterne, high = 4 bis 5 Sterne; bei 3 Sternen kommt beides vor.
local _, ns = ...
local function T(de, en) return { de = de, en = en } end

local inn = {
    low = {
        T("Das Bett war sauber, bis Sie mit Stiefeln darin lagen.", "The bed was clean until you slept in it with your boots on."),
        T("Sie haben nie ein Zimmer gemietet. Sie haben sich in die Ecke gesetzt und ausgeloggt.", "You never rented a room. You sat in a corner and logged out."),
        T("Frühstück gibt es für Gäste, die bezahlen.", "Breakfast is for guests who pay."),
    },
    high = {
        T("Danke! Ihr Ruhestein liegt schon auf dem Kopfkissen.", "Thank you! Your hearthstone is already on the pillow."),
        T("Sie sind der erste Gast, der die Tür benutzt hat.", "You are the first guest who used the door."),
        T("Kommen Sie bald wieder. Sie müssen ja ohnehin.", "Come back soon. You have to anyway."),
    },
}

ns.NPC_REPLIES = {
    [448] = { -- Hogger
        low = {
            T("Sie waren heute schon zum vierten Mal hier. Offenbar gefällt es Ihnen.", "This was your fourth visit today. You seem to like it here."),
            T("Hogger hat Rezension gelesen. Hogger hat Rezension gegessen.", "Hogger read review. Hogger ate review."),
            T("Einen Rücktransport zum Friedhof bieten wir nicht an.", "We do not offer a shuttle to the graveyard."),
        },
        high = {
            T("Hogger weint. Hogger haut trotzdem.", "Hogger cry. Hogger still smash."),
            T("Bringen Sie nächstes Mal vierzig Freunde mit!", "Bring forty friends next time!"),
        },
    },
    [11502] = { -- Ragnaros
        low = {
            T("SIE STANDEN IN EINEM VULKAN!", "YOU WERE STANDING IN A VOLCANO!"),
            T("Eine Klimaanlage ist nicht geplant, Insekt.", "There are no plans for air conditioning, insect."),
            T("Ihre Beschwerde ist leider verbrannt.", "Your complaint has unfortunately burned."),
        },
        high = {
            T("Endlich jemand, der Wärme zu schätzen weiß.", "Finally, someone who appreciates warmth."),
            T("Du darfst als Kohle bleiben.", "You may stay. As charcoal."),
        },
    },
    [3432] = { -- Mankrik
        low = {
            T("Ich suche selbst seit Jahren nach einer Antwort.", "I have been looking for an answer myself for years."),
            T("Ein Stern? Haben Sie wenigstens meine Frau gesehen?", "One star? Have you at least seen my wife?"),
        },
        high = {
            T("Danke. Bitte weitersagen, vor allem ihr.", "Thank you. Please spread the word, especially to her."),
            T("Fünf Sterne tauschen gegen einen Hinweis.", "Will trade the stars for a clue."),
        },
    },
    [6466] = { -- Gamon
        low = {
            T("Sie haben MICH geschlagen!", "You were the one hitting ME!"),
            T("Bitte kommen Sie nicht wieder.", "Please do not come back."),
        },
        high = {
            T("Heute hat mich erst elfmal jemand umgehauen. Schöner Tag.", "I was only knocked out eleven times today. Lovely day."),
            T("Danke. Können Sie das den Schurken zeigen?", "Thank you. Could you show this to the rogues?"),
        },
    },
    [3310] = { -- Doras
        low = {
            T("Dann laufen Sie doch.", "Then walk."),
            T("Umwege sind Teil der Rundreise.", "Detours are part of the scenic tour."),
            T("Der Windreiter hat Sie auch nur mit einem Stern bewertet.", "The wind rider gave you one star too."),
        },
        high = {
            T("Bitte bleiben Sie bis zur Landung sitzen. Es gibt keinen Gurt.", "Please remain seated until landing. There is no seat belt."),
            T("Vielflieger bekommen bei uns den gleichen Preis.", "Frequent flyers pay the same price here."),
        },
    },
    [4949] = { -- Thrall
        low = {
            T("Ich notiere das. Direkt unter die Brennende Legion.", "I will note that. Right below the Burning Legion."),
            T("Der Stuhl bleibt.", "The chair stays."),
        },
        high = {
            T("Lok'tar, Kunde.", "Lok'tar, customer."),
            T("Ihr dürft Euch hinten anstellen, die Drachenköpfe kommen gleich.", "You may queue up, the dragon heads are due any minute."),
        },
    },
    [10181] = { -- Sylvanas
        low = {
            T("Mutig. Sie haben Ihren Namen darunter geschrieben.", "Brave. You signed it with your name."),
            T("Tote beschweren sich seltener.", "The dead complain less."),
        },
        high = {
            T("Ihre Treue wird vermerkt. Dauerhaft.", "Your loyalty is noted. Permanently."),
            T("Schmeichelei hält Sie nicht am Leben.", "Flattery will not keep you alive."),
        },
    },
    [3057] = { -- Cairne
        low = {
            T("Der Aufzug ist sicher. Der Sprung daneben nicht.", "The lift is safe. Jumping next to it is not."),
            T("Die Erdenmutter vergibt Ihnen. Ich überlege noch.", "The Earthmother forgives you. I am still thinking."),
        },
        high = {
            T("Möge Ihr Weg eben sein und ein Geländer haben.", "May your path be level and have a railing."),
        },
    },
    [10184] = { -- Onyxia
        low = {
            T("Sie standen im Schwanz. Das steht am Eingang.", "You stood by the tail. There is a sign at the entrance."),
            T("Tief atmen. Ich mache das auch gleich.", "Take a deep breath. I am about to."),
        },
        high = {
            T("Mein Kopf hängt trotzdem jede Woche an Ihrem Stadttor.", "And yet my head hangs from your city gate every week."),
        },
    },
    [639] = { -- VanCleef
        low = {
            T("Wer baut denn hier das Schiff, Sie oder ich?", "Who is building this ship, you or me?"),
            T("Beschwerden bitte an Sturmwind. Die haben auch nie bezahlt.", "Send complaints to Stormwind. They never paid either."),
        },
        high = {
            T("Wir stellen ein. Maske wird gestellt.", "We are hiring. Mask provided."),
        },
    },
    [6] = { -- Koboldgezücht
        low = { T("Du nehmen Stern! Nicht nehmen Kerze!", "You take star! No take candle!") },
        high = { T("Du nett. Trotzdem nicht nehmen Kerze.", "You nice. Still no take candle.") },
    },
    [412] = { -- Stitches
        low = { T("Dafür haben wir Sie nur bis zur Kreuzung verfolgt.", "And yet we only chased you to the crossroads."),
            T("Ihre Kritik geht unter die Haut. Welche, ist unklar.", "Your criticism gets under the skin. Not sure whose.") },
        high = { T("Danke! Wir haben extra für Sie die Naht erneuert.", "Thank you! We redid the stitches just for you.") },
    },
    [6584] = { -- König Mosh
        low = { T("Sie haben den Boden nicht beben gehört? Unser Fehler.", "You did not hear the ground shake? Our mistake.") },
        high = { T("Raaaaargh. (Übersetzung: Sehr freundlich.)", "Raaaaargh. (Translation: how kind.)") },
    },
    [3654] = { -- Mutanus
        low = { T("Mrglglgl! (Übersetzung: Verklagen Sie mich doch.)", "Mrglglgl! (Translation: so sue me.)") },
        high = { T("Mrgl. (Übersetzung: Dessert ist noch da.)", "Mrgl. (Translation: there is still dessert.)") },
    },
    [1402] = { -- Topper McNabb
        low = { T("Ein Stern? Kupfer wäre mir lieber gewesen.", "One star? I would have preferred copper.") },
        high = { T("Fünf Sterne kann man nicht essen. Kupfer bitte.", "You cannot eat stars. Copper, please.") },
    },
    [1748] = { -- Bolvar
        low = { T("Der Lärm kommt von Ihrem eigenen Reittier.", "That noise is coming from your own mount.") },
        high = { T("Sturmwind dankt. Bitte jetzt den Thronsaal verlassen.", "Stormwind thanks you. Now please leave the throne room.") },
    },
    [10540] = { -- Vol'jin
        low = { T("Bleib locker, Mann. Die Bewertung kommt in den Kessel.", "Stay cool, mon. Your review goes in the cauldron.") },
        high = { T("Die Haare sind echt, Mann. Der Rest ist Voodoo.", "The hair is real, mon. The rest is voodoo."), T("Du bist willkommen. Die Geister sagen, du gibst Trinkgeld.", "You are welcome here. The spirits say you tip well.") },
    },
    [2425] = { -- Varimathras
        low = { T("Verrat? Das Wort höre ich heute zum ersten Mal.", "Betrayal? That is the first time I hear that word today.") },
        high = { T("Endlich vertraut mir jemand. Wie praktisch.", "Finally someone trusts me. How convenient.") },
    },
    [14720] = { -- Saurfang
        low = { T("Ich habe Ihre Rezension gespalten. Und den Tisch.", "I cleaved your review. And the table.") },
        high = { T("Gut. Und jetzt schärfen Sie Ihre Axt.", "Good. Now go sharpen your axe.") },
    },
    [2784] = { -- Magni
        low = { T("Zu laut? Das ist eine Schmiede, Bursche!", "Too loud? This is a forge, laddie!") },
        high = { T("Darauf trinken wir. Darauf auch.", "We will drink to that. And to that too.") },
    },
    [7999] = { -- Tyrande
        low = { T("Ich lebe seit zehntausend Jahren. Ihr Stern wird mir kaum auffallen.", "I have lived for ten thousand years. I will hardly notice your star.") },
        high = { T("Elune dankt. Das Licht bleibt trotzdem aus.", "Elune thanks you. The lights stay off anyway.") },
    },
    [7937] = { -- Mekkadrill
        low = { T("Fehler 404: Beschwerdestelle ist explodiert.", "Error 404: complaints desk has exploded.") },
        high = { T("Danke! Bitte jetzt schnell zurücktreten.", "Thank you! Now please step back quickly.") },
    },
    [68] = { -- Stadtwache von Sturmwind
        low = { T("Die Bank ist da drüben. Die Beschwerdestelle auch nicht.", "The bank is over there. The complaints desk is not.") },
        high = { T("Weitergehen, bitte. Aber mit einem Lächeln.", "Move along, please. But with a smile.") },
    },
    [14508] = { -- Haudrauf Hakenklaue
        low = { T("Arrr! Der Schatz war da. Sie waren zu langsam!", "Arrr! The treasure was there. You were too slow!") },
        high = { T("Arrr! In drei Stunden gibt es wieder Haue!", "Arrr! More brawling in three hours!") },
    },
    [330] = { -- Prinzessin
        low = { T("Oink. (Übersetzung: Majestätsbeleidigung.)", "Oink. (Translation: lese-majesty.)") },
        high = { T("Oink! (Übersetzung: Sie dürfen mir Kuchen bringen.)", "Oink! (Translation: you may bring me pie.)") },
    },
    [327] = { -- Goldzahn
        low = { T("Du nur wollen Zahn!", "You only want tooth!") },
        high = { T("Du gut. Zahn bleiben hier.", "You good. Tooth stay here.") },
    },
    [522] = { -- Mor'Ladim
        low = { T("Der Friedhof hat durchgehend geöffnet. Für Sie besonders.", "The graveyard is always open. Especially for you.") },
        high = { T("Ein Platz neben mir wäre noch frei.", "There is still a free spot next to me.") },
    },
    [2529] = { -- Sohn von Arugal
        low = { T("Ich war die ganze Zeit hinter Ihnen.", "I was behind you the whole time.") },
        high = { T("Wau. Also: Danke.", "Woof. I mean: thank you.") },
    },
    [644] = { -- Rhahk'Zor
        low = { T("Ohne Termin kommt hier keiner durch die Tür.", "Nobody gets through this door without an appointment.") },
        high = { T("Boss sagt, ich darf das ausdrucken.", "Boss says I may print this.") },
    },
    [3975] = { -- Herod
        low = { T("Beim Wirbeln verstehe ich Sie so schlecht!", "I can barely hear you while spinning!") },
        high = { T("Klingen des Lichts, wir haben eine gute Bewertung!", "Blades of Light, we got a good review!") },
    },
    [4275] = { -- Arugal
        low = { T("Die Treppe ist Absicht.", "The stairs are intentional.") },
        high = { T("Sie bekommen einen eigenen Worgen. Er ist schon unterwegs.", "You get your own worgen. It is already on its way.") },
    },
    [3475] = { -- Echeyakee
        low = { T("Sie haben in ein Horn geblasen und sich dann gewundert.", "You blew a horn and then acted surprised.") },
        high = { T("Das Fell ist Naturfarbe.", "The fur is my natural color.") },
    },
    [3098] = { -- Scheckiger Eber
        low = { T("Wir waren zehn. Dann kamen Sie.", "There were ten of us. Then you came.") },
        high = { T("Schön. Der Nächste hinter Ihnen hat schon die Waffe gezogen.", "Lovely. The next in line has already drawn a weapon.") },
    },
    [3242] = { -- Zhevraläufer
        low = { T("Die Hufe hat der Kunde vor Ihnen mitgenommen.", "The customer before you took the hooves.") },
        high = { T("Danke. Bitte trotzdem nicht meine Hufe zählen.", "Thank you. Still, please do not count my hooves.") },
    },
    [3244] = { -- Großer Ebenenschreiter
        low = { T("Wir laufen weg, weil Sie rennen.", "We only run because you do.") },
        high = { T("Hühnchen? Ich habe Beine wie ein Tänzer!", "Chicken? I have the legs of a dancer!") },
    },
    [3425] = { -- Savannenpirscher
        low = { T("Sie haben mich gestreichelt. Mit einem Pfeil.", "You petted me. With an arrow.") },
        high = { T("Schnurr. Näher bitte.", "Purr. Closer, please.") },
    },
}
for _, id in ipairs({ 6929, 6928, 3934, 6746, 6747, 295, 6740, 5111 }) do ns.NPC_REPLIES[id] = inn end
