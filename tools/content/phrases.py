"""Set phrases that get you by, learned whole, as a step of their own before a chapter's story. Their grammar comes later,
if at all, so nothing asks for a form, and they are never wrong options outside their own step.

Eight a step, on two cards of four. Within each four, the second and fourth are typed and said at the end, so keep those
short. Each is (Croatian, English, other right ways to say it). Adding a step to another chapter moves saved steps: it needs
a new CourseProgress version."""

GET_BY = {
    12: ("Order and pay", "Order something and pay for it.", [
        ("The waiter starts with **Izvolite**: what can I get you?", [
            ("Izvolite, što želite?", "Hello, what would you like?", []),
            ("Ja ću kavu.", "I'll have a coffee.", ["Ja ću jednu kavu."]),
            ("To je sve, hvala.", "That's all, thanks.", []),
            ("Može jedan čaj?", "Could I have a tea?", ["Može li jedan čaj?"]),
        ]),
        ("Now the bill.", [
            ("Koliko košta?", "How much is it?", ["Koliko to košta?"]),
            ("Pet eura.", "Five euros.", []),
            ("Račun, molim.", "The bill, please.", ["Molim račun."]),
            ("Mogu li platiti karticom?", "Can I pay by card?", ["Mogu platiti karticom?"]),
        ]),
    ]),
    13: ("About you, and slow down", "Say who you are and ask people to slow down.", [
        ("About you.", [
            ("Imam dvadeset godina.", "I'm twenty years old.", ["Imam 20 godina."]),
            ("Studiram medicinu.", "I'm studying medicine.", ["Ja studiram medicinu."]),
            ("Nisam odavde.", "I'm not from here.", ["Ja nisam odavde."]),
            ("Govorim malo hrvatski.", "I speak a little Croatian.", ["Malo govorim hrvatski."]),
        ]),
        ("When it goes too fast.", [
            ("Možete li govoriti sporije?", "Could you speak more slowly?", []),
            ("Ne razumijem.", "I don't understand.", ["Ja ne razumijem."]),
            ("Kako se to piše?", "How do you spell that?", ["Kako se piše?"]),
            ("Možete li ponoviti?", "Could you say that again?", ["Možete li to ponoviti?"]),
        ]),
    ]),
    15: ("Ask the way", "Ask the way and follow the answer.", [
        ("**Oprostite** (excuse me) opens a question to a stranger.", [
            ("Oprostite, gdje je kolodvor?", "Excuse me, where's the station?", []),
            ("Gdje je izlaz?", "Where's the exit?", []),
            ("Gdje je zahod?", "Where's the toilet?", ["Gdje je WC?"]),
            ("Je li daleko?", "Is it far?", []),
        ]),
        ("What you'll hear back.", [
            ("Skrenite lijevo.", "Turn left.", ["Skrenite ulijevo."]),
            ("Idite ravno.", "Go straight on.", []),
            ("Lijevo, pa desno.", "Left, then right.", []),
            ("Ne, blizu je.", "No, it's close.", []),
        ]),
    ]),
}
