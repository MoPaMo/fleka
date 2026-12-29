import Foundation

/// A short chat for "Text back". Whoever stands by the path writes it, so no line says whether a man or a woman does.
public struct TextChat: Equatable, Sendable {
    public struct Turn: Equatable, Sendable {
        public let message: String
        public let en: String
        public let reply: String
        /// Replies with a mistake, or that answer something else.
        public let wrong: [String]
        public let why: String
    }

    /// The chapter whose words and rules it needs.
    public let chapter: Int
    public let turns: [Turn]

    /// Everything that's Croatian in it, the mistakes too.
    var texts: [String] { turns.flatMap { [$0.message, $0.reply] + $0.wrong } }

    private static func turn(_ message: String, _ en: String, _ reply: String, _ wrong: String, _ other: String, _ why: String) -> Turn {
        Turn(message: message, en: en, reply: reply, wrong: [wrong, other], why: why)
    }

    public static let all: [TextChat] = [
        TextChat(chapter: 3, turns: [
            turn("Što radiš?", "What are you doing?", "Čitam knjigu.", "Čitam knjiga.", "Piješ knjigu.", "Čitam is I'm reading, and knjiga becomes knjigu."),
            turn("Što piješ?", "What are you drinking?", "Pijem vodu.", "Pijem voda.", "Pije vodu.", "Pijem is I'm drinking; pije is he or she."),
            turn("Što trebaš?", "What do you need?", "Trebam šalicu.", "Trebam šalica.", "Trebaš šalicu.", "Trebam is I need; trebaš is you need.")
        ]),
        TextChat(chapter: 3, turns: [
            turn("Što Ana radi?", "What is Ana doing?", "Ana gleda televiziju.", "Ana gleda televizija.", "Ana gledam televiziju.", "Ana gleda, and what she watches ends in -u."),
            turn("Što Goran jede?", "What is Goran eating?", "Goran jede juhu.", "Goran jede juha.", "Goran pije juhu.", "Jede is eats, and juha becomes juhu."),
            turn("Što Ivan pije?", "What is Ivan drinking?", "Ivan pije kavu.", "Ivan pije kava.", "Ivan čita kavu.", "Pije is drinks, and kava becomes kavu.")
        ]),
        TextChat(chapter: 3, turns: [
            turn("Što radiš?", "What are you doing?", "Kuham večeru.", "Kuham večera.", "Spavam večeru.", "Kuham is I'm cooking, and večera becomes večeru."),
            turn("Što trebaš?", "What do you need?", "Trebam ribu.", "Trebam riba.", "Treba ribu.", "Trebam is I need, and riba becomes ribu."),
            turn("Što Ana radi?", "What is Ana doing?", "Ana sluša pjesmu.", "Ana sluša pjesma.", "Ana slušam pjesmu.", "Ana sluša; slušam would be I'm listening.")
        ]),
        TextChat(chapter: 4, turns: [
            turn("Piješ kavu?", "Are you drinking coffee?", "Ne, ne pijem kavu.", "Ne, pijem ne kavu.", "Ne, ne pijem kava.", "Ne goes right before the verb."),
            turn("Trebaš knjigu?", "Do you need a book?", "Ne trebam knjigu.", "Trebam ne knjigu.", "Ne trebam knjiga.", "Ne comes before the verb, and knjiga becomes knjigu."),
            turn("Što radiš?", "What are you doing?", "Još spavam.", "Još spava.", "Nikad spavam.", "Nikad needs ne as well: nikad ne spavam.")
        ]),
        TextChat(chapter: 6, turns: [
            turn("Kamo ideš?", "Where are you going?", "Idem u školu.", "Idem u škola.", "Ide u školu.", "Going into a place takes -u: u školu."),
            turn("Ideš na koncert?", "Are you going to the concert?", "Ne, idem na nogomet.", "Ne, idem u nogomet.", "Ne, ide na nogomet.", "Events take na."),
            turn("Kamo ideš sutra?", "Where are you going tomorrow?", "Sutra idem u Split.", "Sutra idem na Split.", "Sutra ide u Split.", "Towns take u, and I go is idem.")
        ]),
        TextChat(chapter: 6, turns: [
            turn("Kamo putuješ?", "Where are you travelling to?", "Putujem na Krk.", "Putujem u Krk.", "Putuje na Krk.", "Islands take na."),
            turn("Ideš u bolnicu?", "Are you going to the hospital?", "Ne, idem u kino.", "Ne, idem na kino.", "Ne, ide u kino.", "A cinema is a place you go into: u kino."),
            turn("Kamo ideš?", "Where are you going?", "Idem na posao.", "Idem u posao.", "Ideš na posao.", "Going to work takes na.")
        ]),
        TextChat(chapter: 7, turns: [
            turn("Kako se zoveš?", "What's your name?", "Zovem se Marko.", "Zovem Marko.", "Zoveš se Marko.", "The verb is zvati se, so se stays."),
            turn("Kada se vraćaš?", "When are you coming back?", "Vraćam se sutra.", "Vraćam sutra.", "Vraća se sutra.", "Without se you'd be giving something back."),
            turn("Što radiš?", "What are you doing?", "Igram šah.", "Igraš šah.", "Igra se šah.", "Igram is I'm playing.")
        ]),
        TextChat(chapter: 8, turns: [
            turn("Kakvo je vrijeme?", "What's the weather like?", "Hladno je i pada kiša.", "Hladno je i puše kiša.", "Hladno nije pada kiša.", "Rain falls: pada. Wind blows: puše."),
            turn("Tamo je sunčano?", "Is it sunny there?", "Nije, oblačno je.", "Ne je, oblačno je.", "Nema, oblačno je.", "It isn't is nije."),
            turn("Ideš van?", "Are you going out?", "Ne, vani je užasno.", "Ne, van je užasno.", "Ne, vani ide užasno.", "Van is going out, vani is being out.")
        ]),
        TextChat(chapter: 9, turns: [
            turn("Koliko je sati?", "What time is it?", "Točno je pet.", "Točno je u pet.", "Točno je petak.", "u pet means at five, and petak is Friday."),
            turn("Kada dolazi vlak?", "When is the train coming?", "U tri.", "Na tri.", "Je tri.", "At a time of day is u."),
            turn("Ideš u Split u subotu?", "Are you going to Split on Saturday?", "Ne, idem u nedjelju.", "Ne, idem u nedjelja.", "Ne, idem na nedjelju.", "On a day is u, and nedjelja becomes nedjelju.")
        ]),
        TextChat(chapter: 12, turns: [
            turn("Dobar dan! Kako ste?", "Hello! How are you?", "Dobro, hvala.", "Dobar, hvala.", "Laku noć, hvala.", "How you are is dobro. Dobar describes a man or a thing."),
            turn("Što pijete, kavu ili čaj?", "What are you drinking, coffee or tea?", "Jednu kavu, molim Vas.", "Jedna kava, molim Vas.", "Jedan kavu, molim Vas.", "An order is an object: jednu kavu."),
            turn("Izvolite, kava.", "Here you are, coffee.", "Hvala lijepo!", "Sretan put!", "Laku noć!", "Hvala lijepo is thank you very much.")
        ]),
        TextChat(chapter: 15, turns: [
            turn("Gdje si?", "Where are you?", "U kinu sam.", "U kino sam.", "U kinu si.", "Being there takes u kinu, and I am is sam."),
            turn("Gdje je moj telefon?", "Where is my phone?", "Na stolu je.", "Na stol je.", "Na stolu si.", "Where something is: na stolu."),
            turn("Gdje radiš?", "Where do you work?", "Radim u školi.", "Radim u škola.", "Radim u školu.", "In a school is u školi.")
        ]),
        TextChat(chapter: 20, turns: [
            turn("Gdje si?", "Where are you?", "Kod bake sam.", "Kod baka sam.", "Kod baku sam.", "After kod, baka becomes bake."),
            turn("Što piješ?", "What are you drinking?", "Čašu vode.", "Čaša voda.", "Čašu vodu.", "A glass of water: of is the ending, vode."),
            turn("Idemo van?", "Shall we go out?", "Ne, zbog kiše.", "Ne, zbog kiša.", "Ne, zbog kišu.", "After zbog, kiša becomes kiše.")
        ]),
        TextChat(chapter: 24, turns: [
            turn("Što ste jučer radili?", "What did you two do yesterday?", "Plesali smo cijeli dan.", "Plesali su cijeli dan.", "Plesali ste cijeli dan.", "We is smo."),
            turn("Gdje je Ana bila sinoć?", "Where was Ana last night?", "Bila je u kinu.", "Bio je u kinu.", "Bila je u kino.", "Ana is a woman, so bila, and she was in: u kinu."),
            turn("Što je Goran radio?", "What did Goran do?", "Čitao je.", "Čitao si.", "Čitao sam.", "About him it's je.")
        ])
    ]
}

extension LessonPlanner {
    /// The chats you know every word of, the latest first.
    static func chats(vocabulary: Vocabulary, progress: CourseProgress) -> [TextChat] {
        TextChat.all.filter { chat in
            chat.texts.allSatisfy { vocabulary.lemmas(in: $0).allSatisfy(progress.seenWords.contains) }
        }.sorted { $0.chapter > $1.chapter }
    }

    /// The turns of one round: two chats, picked among the four that are closest to where you are. Empty if you can't read two yet.
    public static func chatRound(vocabulary: Vocabulary, progress: CourseProgress, seed: UInt64) -> [TextChat.Turn] {
        var generator = SeededGenerator(seed: seed)
        let near = chats(vocabulary: vocabulary, progress: progress).prefix(4).shuffled(using: &generator)
        guard near.count >= 2 else { return [] }
        return near.prefix(2).flatMap(\.turns)
    }
}
