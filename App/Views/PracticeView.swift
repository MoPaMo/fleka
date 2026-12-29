import SwiftUI
import FlekaCore

/// Everything outside the journey: smart review, weak spots, the grammar, workouts, writing and games.
struct PracticeView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var showCyrillic = false
    @State private var showWriting = ProcessInfo.processInfo.arguments.contains("-screenshotWriting")
    @State private var showGrammar = ProcessInfo.processInfo.arguments.contains("-showGuidebook")
    @State private var showWords = false
    @State private var notice: String?
    @State private var shownSpot: WeakSpot?

    private var progress: CourseProgress { store.progress }
    private var chapters: [Chapter] { content.chapters }

    private var genderUnlocked: Bool {
        chapters.contains { $0.number >= MiniGame.genderChapter && progress.level($0.id) > 0 }
    }

    /// Left to right, so the pinned title bar and the hero below it meet without a seam.
    private var heroGradient: LinearGradient {
        LinearGradient(colors: [Theme.adaptive(light: 0x0DA58A, dark: 0x1F5E52), Theme.adaptive(light: 0x1478AA, dark: 0x1D3F7A)],
                       startPoint: .leading, endPoint: .trailing)
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("Practice")
                .font(Theme.heading(28))
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 8)
                .background(heroGradient.ignoresSafeArea(edges: .top))
            ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero
                VStack(alignment: .leading, spacing: 18) {
                    WeakSpotsSection(spots: progress.weakSpots(), chapters: chapters) { shownSpot = $0 }

                    SectionTitle(text: "Skill practice").padding(.top, 14)
                    PracticeRow(title: "Grammar", subtitle: grammarSubtitle, symbol: "book.fill",
                                color: Theme.orange, edge: Theme.orangeEdge) {
                        showGrammar = true
                    }
                    let words = progress.lookedUpWords(chapters: chapters)
                    let weakWords = words.filter(\.lookup.isWeak).count
                    PracticeRow(title: "Words", subtitle: wordsSubtitle(words.count, weak: weakWords),
                                symbol: "character.book.closed.fill", color: Theme.green, edge: Theme.greenEdge,
                                badge: weakWords > 0 ? "\(weakWords)" : nil, enabled: !words.isEmpty) {
                        showWords = true
                    }
                    PracticeRow(title: "Listen", subtitle: Settings.listeningAllowed ? "Ears only" : "Paused for now",
                                symbol: "speaker.wave.2.fill", color: Theme.blue, edge: Theme.blueEdge,
                                enabled: Settings.listeningAllowed) {
                        open(LessonPlan.practice(.listening, chapters: chapters, progress: progress, vocabulary: content.vocabulary), otherwise: "Start a chapter first.")
                    }
                    PracticeRow(title: "Speak", subtitle: Settings.speakingAllowed ? "Say it out loud" : "Off or paused",
                                symbol: "mic.fill", color: Theme.teal, edge: Theme.tealEdge, enabled: Settings.speakingAllowed) {
                        open(LessonPlan.practice(.speaking, chapters: chapters, progress: progress, vocabulary: content.vocabulary),
                             otherwise: "Speaking comes in each chapter's second practice step.")
                    }
                    PracticeRow(title: "Write", subtitle: "A short chat with Grandma", symbol: "pencil",
                                color: Theme.purple, edge: Theme.purpleEdge) {
                        showWriting = true
                    }
                    PracticeRow(title: "Cyrillic", subtitle: cyrillicSubtitle, symbol: "character.bubble.fill",
                                color: Theme.blue, edge: Theme.blueEdge) {
                        showCyrillic = true
                    }

                    SectionTitle(text: "Games").padding(.top, 14)
                    ForEach(MiniGame.allCases, id: \.self) { game in
                        let open = isOpen(game)
                        PracticeRow(title: game.title, subtitle: subtitle(game, open: open), symbol: game.symbol, color: game.color, edge: game.edge,
                                    badge: open && !progress.hasPlayed(game) ? "New" : nil, enabled: open) {
                            router.game = .practice(game)
                        }
                    }
                }
                .padding(20)
                .background(Theme.bg)
            }
            }
            .scrollIndicators(.hidden)
            // Pulling down shows more gradient above the hero, not a white gap.
            .background {
                VStack(spacing: 0) {
                    heroGradient.frame(height: 420)
                    Theme.bg
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .sheet(isPresented: $showWriting) { WritingListView() }
        .sheet(isPresented: $showCyrillic) { CyrillicListView() }
        .sheet(item: $shownSpot) { spot in
            if let info = SpotInfo(key: spot.key, chapters: chapters) {
                WeakSpotSheet(spot: spot, info: info, errors: progress.errors(for: spot.key), sentence: { id in
                    chapters.lazy.compactMap { $0.sentence(id) }.first
                }) {
                    shownSpot = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        open(LessonPlan.weakSpot(spot, chapters: chapters, progress: progress, vocabulary: content.vocabulary,
                                                 analyzer: content.analyzer), otherwise: "No practice items for this yet.")
                    }
                }
            }
        }
        .onAppear {
            // CI screenshots: -showSpot opens the worst weak spot.
            if ProcessInfo.processInfo.arguments.contains("-showSpot") { shownSpot = progress.weakSpots().first }
        }
        .sheet(isPresented: $showWords) {
            let words = progress.lookedUpWords(chapters: chapters)
            WordsView(words: words) {
                showWords = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    open(LessonPlan.words(words, chapters: chapters, progress: progress, vocabulary: content.vocabulary),
                         otherwise: "No practice items for these yet.")
                }
            }
        }
        .sheet(isPresented: $showGrammar) {
            GrammarBookView(section: ProcessInfo.processInfo.arguments.contains("-showGuidebook") ? .chapters
                            : grammarRows.isEmpty ? .topics : .weakest)
        }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) {}
        }
    }

    private var cyrillicSubtitle: String {
        let done = Cyrillic.groups.filter { store.isCyrillicDone($0.id) }.count
        return done == 0 ? "Read Serbian letters" : "\(done) of \(Cyrillic.groups.count) letter groups"
    }

    private var grammarRows: [GrammarRow] { GrammarRow.all(chapters, progress: progress) }

    private var grammarSubtitle: String {
        let rusty = grammarRows.filter { $0.isRusty }.count
        return rusty == 0 ? "Rules, tables and how well they stick" : rusty == 1 ? "1 rule is rusty" : "\(rusty) rules are rusty"
    }

    private func isOpen(_ game: MiniGame) -> Bool {
        switch game {
        case .sort: return genderUnlocked
        case .ear: return Settings.listeningAllowed
        default: return true
        }
    }

    private func subtitle(_ game: MiniGame, open: Bool) -> String {
        guard open else {
            return game == .ear ? "Paused for now" : "Opens in \(Journey.stop(chapter: MiniGame.genderChapter).town) (EC \(MiniGame.genderChapter))"
        }
        let line = switch game {
        case .pairs: "Words and meanings, fast"
        case .speed: progress.counter("speedBest") > 0 ? "60 seconds · best \(progress.counter("speedBest"))" : "60 seconds, as many as you can"
        case .sprint: "All right before time's up"
        case .ear: "Hear it, tap what it means"
        case .sort: "Sort nouns by gender"
        case .chat: "Pick your reply"
        case .crossword: "Fill in the missing words"
        case .odd: "Which word doesn't belong?"
        case .table: "Put the forms in place"
        case .lives: progress.counter("livesBest") > 0 ? "Three mistakes · best \(progress.counter("livesBest"))" : "Go until your third mistake"
        case .cases: "Which case is it?"
        case .spell: "Tap the letters in order"
        case .bubbles: "Catch the pieces in order"
        }
        let stars = progress.stars(GameStart.practice(game).spot)
        return stars > 0 ? "\(line)\n\(stars) of \(MiniGame.levels) stars" : line
    }

    private func wordsSubtitle(_ count: Int, weak: Int) -> String {
        if weak > 0 { return weak == 1 ? "1 you keep looking up" : "\(weak) you keep looking up" }
        return count == 0 ? "Tap a word in a lesson to look it up" : count == 1 ? "1 word looked up" : "\(count) words looked up"
    }

    private func open(_ plan: LessonPlan?, otherwise message: String) {
        if let plan { router.lesson = plan } else { notice = message }
    }

    private func practise(_ point: GrammarPoint) {
        open(LessonPlan.point(point, chapters: chapters, progress: progress, vocabulary: content.vocabulary),
             otherwise: "No practice items for this point yet.")
    }

    // MARK: - Hero: today's smart review

    private func dueText(_ due: Int) -> String {
        let rules = "\(due) grammar point\(due == 1 ? " is" : "s are") ready to review before you forget"
        let mistakes = LessonPlan.earlierMistakes(chapters, progress: progress).count
        return mistakes == 0 ? rules + "." : rules + ", along with \(mistakes) earlier mistake\(mistakes == 1 ? "" : "s")."
    }

    /// What Strengthen practises: all weak spots at once, or your weakest rule once they're done for today.
    private func strengthenText(spots: Int, weakest: GrammarRow?) -> String {
        if spots > 1 { return "Nothing is due. Practise your weak spots together: \(spots) left for today." }
        if spots == 1 { return "Nothing is due. Practise your weak spot: 1 left for today." }
        guard let weakest else { return "Finish your first step and reviews will appear here." }
        let done = progress.weakSpots().isEmpty ? "Nothing is due." : "Your weak spots are done for today."
        return "\(done) Practise your weakest point: \(weakest.point.title)."
    }

    private func strengthen(_ weakest: GrammarRow?) {
        if let plan = LessonPlan.weakSpots(chapters: chapters, progress: progress, vocabulary: content.vocabulary, analyzer: content.analyzer) {
            router.lesson = plan
        } else if let weakest {
            practise(weakest.point)
        }
    }

    private var hero: some View {
        let due = LessonPlanner.duePoints(chapters: chapters, memory: progress.memory, now: .now).count
        let weakest = grammarRows.first
        // Counted like the list below: a spot this course no longer explains stays out.
        let spotsLeft = progress.openSpots(now: .now).filter { SpotInfo(key: $0.key, chapters: chapters) != nil }.count
        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(due > 0 ? "Smart review" : "Strengthen")
                        .font(Theme.heading(22, relativeTo: .title2))
                        .foregroundStyle(.white)
                    Text(due > 0 ? dueText(due) : strengthenText(spots: spotsLeft, weakest: weakest))
                        .font(Theme.font(16, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        if due > 0 {
                            open(LessonPlan.review(chapters, progress: progress, vocabulary: content.vocabulary),
                                 otherwise: "Nothing to review right now.")
                        } else {
                            strengthen(weakest)
                        }
                    } label: {
                        Text("Start")
                    }
                    .buttonStyle(ChunkyButtonStyle(.white(Theme.blueEdge)))
                    .frame(width: 150)
                    .disabled(due == 0 && spotsLeft == 0 && weakest == nil)
                    .padding(.top, 6)
                }
                .padding(20)
                Spacer(minLength: 0)
                Mascot(mood: .happy)
                    .frame(width: 118, height: 118)
                    .padding(.trailing, 4)
                    .padding(.bottom, 4)
            }
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.white.opacity(0.16)))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .background(heroGradient)
    }

}

/// A practice row: title on the left, a big round icon on the right that runs off the card's bottom.
struct PracticeRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    let color: Color
    let edge: Color
    var badge: String? = nil
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(Theme.heading(22, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    Text(subtitle).font(Theme.font(15, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.leading, 20)
                .padding(.vertical, 22)
                Spacer(minLength: 0)
                IconBadge(symbol: symbol, color: enabled ? color : Theme.stone, edge: enabled ? edge : Theme.stoneDark, size: 84)
                    .padding(.trailing, 18)
                    .offset(y: 18)
            }
            .frame(maxWidth: .infinity, minHeight: 96)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.bg)
                    .shadow(color: Theme.line, radius: 0, y: 2)
            )
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
            .overlay(alignment: .topTrailing) {
                if let badge { CountBadge(text: badge).offset(x: 8, y: -10) }
            }
            .opacity(enabled ? 1 : 0.6)
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

