import AppIntents
import SwiftUI
import WidgetKit
import FlekaCore

// MARK: - Word of the day

/// A word you've met, a new one each day.
struct WordWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FlekaWord", provider: WordProvider()) { entry in
            WordView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Color(hex: 0x12B5A5), Color(hex: 0x0B7A70)], startPoint: .top, endPoint: .bottom)
                }
        }
        .configurationDisplayName("Word of the day")
        .description("A word from your lessons, in a sentence you've practised.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct WordEntry: TimelineEntry {
    let date: Date
    let word: WidgetDeck.Vocab?
    /// False until the app has shared anything with the widget.
    let linked: Bool

    static let sample = WordEntry(date: .now, word: WidgetDeck.Vocab(word: "pas", meaning: "dog", gender: "masculine",
                                                                     example: "Pas je velik.", translation: "The dog is big."),
                                  linked: true)
}

struct WordProvider: TimelineProvider {
    func placeholder(in context: Context) -> WordEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (WordEntry) -> Void) {
        let today = word(at: .now, from: WidgetShare.readDeck())
        // The widget gallery shows a sample until there is something real.
        completion(today.word == nil && context.isPreview ? .sample : today)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WordEntry>) -> Void) {
        let deck = WidgetShare.readDeck()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        // A week ahead, so the word turns over at midnight even if the app stays closed.
        let entries = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
            .map { word(at: $0, from: deck) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func word(at date: Date, from deck: WidgetDeck?) -> WordEntry {
        WordEntry(date: date, word: deck?.word(on: CourseProgress.day(date, .current)), linked: deck != nil)
    }
}

struct WordView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WordEntry

    var body: some View {
        Group {
            if family == .systemSmall { small } else { medium }
        }
        .foregroundStyle(.white)
    }

    private var small: some View {
        ZStack(alignment: .bottomTrailing) {
            fleka.frame(width: 114)
            VStack(alignment: .leading, spacing: 1) {
                Heading("TODAY'S WORD")
                if let word = entry.word {
                    Text(word.word).font(.widget(28)).lineLimit(1).minimumScaleFactor(0.5)
                    Text(word.meaning).font(.widget(13, .bold)).lineLimit(2).opacity(0.9)
                } else {
                    Text(missing).font(.widget(14, .bold)).lineLimit(3)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(13)
        }
    }

    private var medium: some View {
        HStack(alignment: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                Heading("WORD OF THE DAY")
                if let word = entry.word {
                    HStack(spacing: 7) {
                        Text(word.word).font(.widget(29)).lineLimit(1).minimumScaleFactor(0.5)
                        if let gender = word.gender {
                            Text(gender)
                                .font(.widget(10))
                                .fixedSize()
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(.white.opacity(0.22), in: Capsule())
                        }
                    }
                    Text(word.meaning).font(.widget(14, .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 2)
                    if let example = word.example {
                        Text(example).font(.widget(15)).lineLimit(2).minimumScaleFactor(0.7)
                        Text(word.translation ?? "").font(.widget(12, .bold)).opacity(0.75)
                            .lineLimit(1).minimumScaleFactor(0.6)
                    }
                } else {
                    Text(missing).font(.widget(15, .bold))
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding([.top, .leading, .bottom], 15)
            fleka.frame(width: 136)
        }
    }

    private var missing: String {
        entry.linked ? "Finish a lesson and I'll fetch you words." : "Open Fleka once"
    }

    private var fleka: some View {
        Image(decorative: "WidgetRead")
            .resizable()
            .inFullColour()
            .scaledToFit()
    }
}

// MARK: - Quick quiz

/// Your place in the quiz, kept by the widget itself.
enum QuizStore {
    static let kind = "FlekaQuiz"
    private static let key = "quiz"

    static func load() -> QuizState {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(QuizState.self, from: $0) } ?? QuizState()
    }

    static func save(_ state: QuizState) {
        if let data = try? JSONEncoder().encode(state) { UserDefaults.standard.set(data, forKey: key) }
    }
}

/// A tap on one of the answers. The widget redraws itself afterwards.
struct AnswerIntent: AppIntent {
    static let title: LocalizedStringResource = "Answer the quiz"
    static let isDiscoverable = false

    @Parameter(title: "Question") var question: String
    @Parameter(title: "Answer") var option: String

    init() {}

    init(question: String, option: String) {
        self.question = question
        self.option = option
    }

    func perform() async throws -> some IntentResult {
        guard let deck = WidgetShare.readDeck() else { return .result() }
        var state = QuizStore.load()
        state.answer(option, to: question, in: deck)
        QuizStore.save(state)
        return .result()
    }
}

struct NextQuestionIntent: AppIntent {
    static let title: LocalizedStringResource = "Next question"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        var state = QuizStore.load()
        state.next()
        QuizStore.save(state)
        return .result()
    }
}

/// One question at a time, answered on the Home Screen.
struct QuizWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: QuizStore.kind, provider: QuizProvider()) { entry in
            QuizView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Color(hex: entry.colours.top), Color(hex: entry.colours.bottom)],
                                   startPoint: .top, endPoint: .bottom)
                }
        }
        .configurationDisplayName("Quick quiz")
        .description("One question at a time from your lessons. Tap to answer.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct QuizEntry: TimelineEntry {
    let date: Date
    let quiz: WidgetDeck.Quiz?
    let picked: String?
    let right: Int
    let linked: Bool

    /// nil while the question is open, then whether your tap was right.
    var correct: Bool? { picked.map { $0 == quiz?.answer } }

    var colours: (top: UInt32, bottom: UInt32) {
        guard let correct else { return (0x6C63E8, 0x453BB0) }
        return correct ? (0x58CC02, 0x3F9402) : (0xE5484D, 0xA52A2F)
    }

    var art: String {
        guard let correct else { return "WidgetNudge" }
        return correct ? "WidgetDone" : "WidgetUrgent"
    }

    static let sample = QuizEntry(date: .now,
                                  quiz: WidgetDeck.Quiz(id: "sample", prompt: "___ jutro!", meaning: "Good morning!",
                                                        options: ["Dobra", "Dobar", "Dobro"], answer: "Dobro"),
                                  picked: nil, right: 0, linked: true)
}

struct QuizProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuizEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (QuizEntry) -> Void) {
        let now = current()
        completion(now.quiz == nil && context.isPreview ? .sample : now)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuizEntry>) -> Void) {
        let calendar = Calendar.current
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
        // Your taps redraw it by themselves; midnight brings a fresh mix and a new count.
        completion(Timeline(entries: [current()], policy: .after(midnight)))
    }

    private func current() -> QuizEntry {
        let now = Date.now
        guard let deck = WidgetShare.readDeck() else {
            return QuizEntry(date: now, quiz: nil, picked: nil, right: 0, linked: false)
        }
        var state = QuizStore.load()
        let quiz = state.show(deck, day: CourseProgress.day(now, .current))
        QuizStore.save(state)
        return QuizEntry(date: now, quiz: quiz, picked: state.picked, right: state.right, linked: true)
    }
}

struct QuizView: View {
    @Environment(\.widgetRenderingMode) private var rendering
    let entry: QuizEntry

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 6) {
                question.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                Image(decorative: entry.art)
                    .resizable()
                    .inFullColour()
                    .scaledToFit()
                    .frame(width: 100)
            }
            if let quiz = entry.quiz { keys(quiz).frame(height: 35) }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.top, 13)
        .padding(.bottom, 14)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 2) {
            Heading(heading)
            if let quiz = entry.quiz {
                if entry.picked == nil {
                    Text(quiz.prompt).font(.widget(21)).lineLimit(2).minimumScaleFactor(0.6)
                    Text(quiz.meaning).font(.widget(12, .bold)).opacity(0.8).lineLimit(2).minimumScaleFactor(0.7)
                } else {
                    Text(quiz.solved).font(.widget(19)).lineLimit(1).minimumScaleFactor(0.6)
                    Text(reason(quiz)).font(.widget(11, .bold)).opacity(0.85).lineLimit(3).minimumScaleFactor(0.8)
                }
            } else {
                Text(entry.linked ? "Finish a lesson and I'll have questions for you." : "Open Fleka once")
                    .font(.widget(15, .bold))
            }
        }
    }

    private var heading: String {
        if let correct = entry.correct { return correct ? "TOČNO!" : "NOT QUITE" }
        return entry.right == 0 ? "QUICK QUIZ" : "QUICK QUIZ · \(entry.right) RIGHT TODAY"
    }

    /// The rule behind the answer (it may mark the ending in bold), or else what the sentence means.
    private func reason(_ quiz: WidgetDeck.Quiz) -> AttributedString {
        let text = quiz.explain ?? quiz.meaning
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }

    /// The answers to tap; afterwards your pick, the right one and Next.
    private func keys(_ quiz: WidgetDeck.Quiz) -> some View {
        HStack(spacing: 6) {
            if let picked = entry.picked {
                if picked != quiz.answer {
                    KeyButton(quiz.label(picked), symbol: "xmark", ink: .white, face: .white.opacity(0.18))
                }
                KeyButton(quiz.label(quiz.answer), symbol: "checkmark", ink: ink, face: face)
                Button(intent: NextQuestionIntent()) {
                    KeyButton("Next", ink: .white, face: .black.opacity(0.22))
                }
                .buttonStyle(.plain)
            } else {
                ForEach(quiz.options, id: \.self) { option in
                    Button(intent: AnswerIntent(question: quiz.id, option: option)) {
                        KeyButton(quiz.label(option), ink: ink, face: face)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // White keys with coloured letters. A tinted Home Screen would swallow those, so there the keys are see-through.
    private var ink: Color { rendering == .fullColor ? Color(hex: entry.colours.bottom) : .white }
    private var face: Color { rendering == .fullColor ? .white : .white.opacity(0.2) }
}

// MARK: - Parts

/// The small line at the top of a widget.
struct Heading: View {
    private let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.widget(10)).tracking(0.5).opacity(0.75).lineLimit(1)
    }
}

/// A key that looks pressable, as in the lessons.
struct KeyButton: View {
    private let title: String
    private let symbol: String?
    private let ink: Color
    private let face: Color

    init(_ title: String, symbol: String? = nil, ink: Color, face: Color) {
        self.title = title
        self.symbol = symbol
        self.ink = ink
        self.face = face
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        HStack(spacing: 4) {
            if let symbol { Image(systemName: symbol).font(.system(size: 11, weight: .black)) }
            Text(title).font(.widget(15)).lineLimit(1).minimumScaleFactor(0.6)
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(face, in: shape)
        .background(shape.fill(.black.opacity(0.22)).offset(y: 3))
    }
}

extension Font {
    static func widget(_ size: CGFloat, _ weight: Weight = .heavy) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
