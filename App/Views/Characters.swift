import SwiftUI
import FlekaCore

/// How a cast member looks right now: talking, pleased with your answer, or sorry it was wrong.
enum CastMood: Equatable {
    case neutral, happy, sad
}

/// Everyone who says the lesson sentences. The raw value is their image; tools/art/draw_fleka.py draws them.
enum Cast: String, CaseIterable {
    case ana = "CastAna", ivan = "CastIvan", baka = "CastBaka", fleka = "Fleka"
    case goran = "CastGoran", ivana = "CastIvana", luka = "CastLuka"

    /// Whoever a story line names, which is their image without "Cast": ana, goran, fleka. Nil is the narrator.
    init?(who: String?) {
        guard let cast = Self.allCases.first(where: { $0.rawValue.replacingOccurrences(of: "Cast", with: "").lowercased() == who })
        else { return nil }
        self = cast
    }

    var name: String {
        switch self {
        case .ana: return "Ana"
        case .ivan: return "Ivan"
        case .baka: return "Baka Mara"
        case .fleka: return "Fleka"
        case .goran: return "Goran"
        case .ivana: return "Ivana"
        case .luka: return "Luka"
        }
    }

    /// The mouth-open frame shown every other beat while the voice reads: the same pose, so nothing else moves.
    var talkImage: String { rawValue + "Talk" }

    /// The image for a mood: CastAna, CastAnaHappy, CastAnaSad; Fleka has moods of his own.
    func image(_ mood: CastMood) -> String {
        if self == .fleka {
            switch mood {
            case .neutral: return "Fleka"
            case .happy: return "FlekaHappy"
            case .sad: return "FlekaOops"
            }
        }
        switch mood {
        case .neutral: return rawValue
        case .happy: return rawValue + "Happy"
        case .sad: return rawValue + "Sad"
        }
    }

    /// The same speaker for the same sentence, every time.
    static func pick(_ key: String) -> Cast {
        var hash: UInt32 = 2_166_136_261
        for byte in key.utf8 { hash = (hash ^ UInt32(byte)) &* 16_777_619 }
        return allCases[Int(hash % UInt32(allCases.count))]
    }
}

/// A cast member, or their shadow where the journey hasn't reached yet. A change of mood pops.
struct CharacterView: View {
    let cast: Cast
    var mood: CastMood = .neutral
    var silhouette = false
    /// Face left instead of right.
    var mirrored = false
    /// Breathe gently while idle.
    var idle = false
    /// Move the mouth, while the voice reads their line.
    var talking = false
    @State private var pop = false
    @State private var breathe = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Mouth open or closed, beat by beat: uneven, like syllables.
    private static let syllables = [true, false, true, true, false, true, false, false]
    /// CI recordings: -talk moves the mouth without a voice.
    private static let alwaysTalks = ProcessInfo.processInfo.arguments.contains("-talk")

    var body: some View {
        Group {
            if silhouette {
                Image(cast.image(.neutral)).resizable().renderingMode(.template).scaledToFit().foregroundStyle(Theme.stone)
            } else if (talking || Self.alwaysTalks) && mood == .neutral && !reduceMotion {
                TimelineView(.periodic(from: .now, by: 0.18)) { context in
                    let beat = Int(context.date.timeIntervalSinceReferenceDate / 0.18) % Self.syllables.count
                    Image(Self.syllables[beat] ? cast.talkImage : cast.image(.neutral)).resizable().scaledToFit()
                }
            } else {
                Image(cast.image(mood)).resizable().scaledToFit()
            }
        }
        .scaleEffect(x: mirrored ? -1 : 1, y: 1)
        .scaleEffect(x: 1, y: breathe ? 1.015 : 1, anchor: .bottom)
        .scaleEffect(pop ? 1.04 : 1, anchor: .bottom)
        .accessibilityHidden(true)
        .onChange(of: mood) { _, _ in
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 0.15)) { pop = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { pop = false }
            }
        }
        .onAppear {
            guard idle, !reduceMotion, !silhouette else { return }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) { breathe = true }
        }
    }
}

/// A speech bubble with a tail pointing left, to the speaker.
struct BubbleShape: Shape {
    var radius: CGFloat = 16
    var tail: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let r = min(radius, rect.height / 2)
        let left = rect.minX + tail
        let tailBottom = rect.maxY - r - 2
        let tailTop = max(rect.minY + r, tailBottom - 20)
        var p = Path()
        p.move(to: CGPoint(x: left + r, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r,
                 startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r,
                 startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: left + r, y: rect.maxY))
        p.addArc(center: CGPoint(x: left + r, y: rect.maxY - r), radius: r,
                 startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: left, y: tailBottom))
        p.addLine(to: CGPoint(x: rect.minX, y: tailBottom + 4))
        p.addLine(to: CGPoint(x: left, y: tailTop))
        p.addLine(to: CGPoint(x: left, y: rect.minY + r))
        p.addArc(center: CGPoint(x: left + r, y: rect.minY + r), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct SpeechBubble<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.vertical, 12)
            .padding(.leading, 26)
            .padding(.trailing, 16)
            .background(BubbleShape().fill(Theme.bg))
            .overlay(BubbleShape().stroke(Theme.line, lineWidth: 2))
    }
}

/// A cast member saying something: the figure on the left, the bubble on the right.
struct SpeakerLine<Content: View>: View {
    let cast: Cast
    var mood: CastMood = .neutral
    var height: CGFloat = 150
    @ViewBuilder var content: () -> Content
    @EnvironmentObject private var speaker: Speaker

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            CharacterView(cast: cast, mood: mood, talking: speaker.isSpeaking)
                .characterFrame(cast, height: height)
            SpeechBubble(content: content)
                .padding(.bottom, height * 0.28)
                .layoutPriority(1)  // before the spacer, so text only wraps where the screen ends
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A sentence whose words you can tap: dotted underlines, a bubble with the word and its meaning, and the word spoken.
/// Croatian or English, it works the same. New words are purple; a blank shows the chosen word.
struct HintText: View {
    private let tokens: [String]
    /// What a tap on each token shows: nothing for the and a, two words where English has one (shaving = brijati + se).
    private let words: [[Word]]
    private let newWords: Set<String>
    private let gap: String?
    private let size: CGFloat
    private let isEnglish: Bool
    private let lookUp: (String, [Word]) -> Void
    private let closed: () -> Void

    /// Croatian. Every word of a fixed phrase like laku noć shows "good night". `only` limits what can be tapped, and
    /// `hidden` is a word that is the answer, so its meaning isn't given away.
    /// `senses` are the words that mean something else in this sentence.
    init(text: String, senses: [String: String]? = nil, vocabulary: Vocabulary, newWords: Set<String> = [], only: Set<String>? = nil, hidden: String? = nil,
         gap: String? = nil, size: CGFloat = 19, lookUp: @escaping (String, [Word]) -> Void) {
        let tokens = text.split(separator: " ").map(String.init)
        self.tokens = tokens
        words = zip(tokens, vocabulary.lookup(tokens.map(Self.core), senses: senses)).map { token, word in
            guard let word, Self.core(token) != hidden, only?.contains(word.lemma) ?? true else { return [] }
            return [word]
        }
        self.newWords = newWords
        self.gap = gap
        self.size = size
        isEnglish = false
        self.lookUp = lookUp
        closed = {}
    }

    /// English: a tap shows the Croatian word in its dictionary form. The right form stays yours to find.
    init(english sentence: Sentence, vocabulary: Vocabulary, newWords: Set<String> = [], only: Set<String>? = nil,
         size: CGFloat = 19, lookUp: @escaping (String, [Word]) -> Void, closed: @escaping () -> Void = {}) {
        tokens = sentence.en.split(separator: " ").map(String.init)
        words = vocabulary.lookup(english: sentence).map { behind in behind.filter { only?.contains($0.lemma) ?? true } }
        self.newWords = newWords
        gap = nil
        self.size = size
        isEnglish = true
        self.lookUp = lookUp
        self.closed = closed
    }

    private static func core(_ token: String) -> String {
        token.contains(Blank.marker) ? "" : token.trimmingCharacters(in: .punctuationCharacters.union(.symbols))
    }

    /// What the voice says: the word as it stands there, or, behind an English one, the dictionary form.
    private func spoken(_ index: Int) -> String {
        guard isEnglish else { return tokens[index].trimmingCharacters(in: .punctuationCharacters) }
        return words[index].map { String($0.entry.prefix { $0 != "(" }).trimmingCharacters(in: .whitespaces) }.joined(separator: " ")
    }

    var body: some View {
        FlowLayout(spacing: 5, lineSpacing: 8) {
            ForEach(tokens.indices, id: \.self) { index in
                if tokens[index].contains(Blank.marker) {
                    GapToken(token: tokens[index], fill: gap, size: size)
                } else {
                    HintWord(token: tokens[index], words: words[index],
                             isNew: words[index].contains { newWords.contains($0.lemma) }, size: size,
                             tapped: { lookUp(spoken(index), words[index]) }, closed: closed)
                }
            }
        }
    }
}

private struct HintWord: View {
    let token: String
    let words: [Word]
    let isNew: Bool
    let size: CGFloat
    let tapped: () -> Void
    let closed: () -> Void
    @State private var show = false

    var body: some View {
        if words.isEmpty {
            Text(token)
                .font(Theme.font(size, .medium, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .padding(.bottom, 4)
        } else {
            Button {
                show = true
                Haptics.tap()
                tapped()
            } label: {
                Text(token)
                    .font(Theme.font(size, isNew ? .bold : .medium, relativeTo: .title3))
                    .foregroundStyle(isNew ? Theme.purpleText : Theme.ink)
                    .padding(.bottom, 4)
                    .overlay(alignment: .bottom) {
                        DottedLine()
                            .stroke(isNew ? Theme.purpleText : Theme.muted,
                                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 5]))
                            .frame(height: 2)
                    }
            }
            .buttonStyle(.plain)
            .popover(isPresented: $show, arrowEdge: .top) {
                VStack(spacing: 10) {
                    ForEach(words, id: \.lemma) { word in
                        VStack(spacing: 2) {
                            if let picture = word.pic { PictureView(name: picture, size: 44).padding(.bottom, 4) }
                            Text(word.entry).font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                            Text(word.en).font(Theme.font(17, .medium)).foregroundStyle(Theme.inkSoft)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .presentationCompactAdaptation(.popover)
                .presentationBackground(Theme.surface)
            }
            .onChange(of: show) { _, isShown in
                if !isShown { closed() }
            }
            .accessibilityLabel(token)
            .accessibilityHint(words.map { "\($0.entry): \($0.en)" }.joined(separator: "; "))
        }
    }
}

private struct GapToken: View {
    let token: String
    let fill: String?
    let size: CGFloat

    var body: some View {
        let parts = token.components(separatedBy: Blank.marker)
        HStack(spacing: 0) {
            Text(parts.first ?? "").foregroundStyle(Theme.ink)
            Text(fill ?? " ")
                .foregroundStyle(Theme.blueText)
                .frame(minWidth: 64)
                .padding(.bottom, 2)
                .overlay(alignment: .bottom) { Rectangle().fill(fill == nil ? Theme.muted : Theme.blueText).frame(height: 2) }
            Text(parts.count > 1 ? parts[1] : "").foregroundStyle(Theme.ink)
        }
        .font(Theme.font(size, .semibold, relativeTo: .title3))
        .padding(.bottom, 4)
        .accessibilityLabel(fill.map { "Blank, filled with \($0)" } ?? "Blank")
    }
}

struct DottedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 1, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.midY))
        return p
    }
}

/// A speaker button that sits in a bubble before the sentence.
struct SpeakerGlyph: View {
    var size: CGFloat = 22
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: size, weight: .bold))
                .foregroundStyle(Theme.blueText)
                .frame(width: size * 1.6, height: size * 1.4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play the sentence")
    }
}

extension View {
    /// Sizes a cast member by height and trims the empty canvas at their sides, so they stand close
    /// to whatever is next to them. Fleka's canvas is square and he is wide, so he keeps more.
    func characterFrame(_ cast: Cast, height: CGFloat) -> some View {
        let wide = cast == .fleka
        return frame(width: height * (wide ? 0.96 : 0.833), height: height, alignment: .bottom)
            .padding(.horizontal, -height * (wide ? 0.05 : 0.15))
    }
}
