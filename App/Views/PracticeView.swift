import SwiftUI
import FlekaCore

/// Everything outside the journey: smart review, mistakes, workouts, games, writing and grammar strength.
struct PracticeView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var showCyrillic = false
    @State private var showWriting = ProcessInfo.processInfo.arguments.contains("-screenshotWriting")
    @State private var showGuidebook = ProcessInfo.processInfo.arguments.contains("-showGuidebook")
    @State private var showAllGrammar = false
    @State private var showTables = false
    @State private var showWords = false
    @State private var notice: String?
    @State private var shownSpot: WeakSpot?

    private var progress: CourseProgress { store.progress }
    private var chapters: [Chapter] { content.chapters }

    private var genderUnlocked: Bool {
        chapters.contains { $0.number >= 10 && progress.level($0.id) > 0 }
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
                    let mistakes = progress.mistakes.count
                    PracticeRow(title: "Mistakes", subtitle: mistakes == 0 ? "Nothing to fix right now" : "Fix what tripped you up",
                                symbol: "arrow.triangle.2.circlepath", color: Theme.orange, edge: Theme.orangeEdge,
                                badge: mistakes > 0 ? (mistakes > 30 ? "30+" : "\(mistakes)") : nil, enabled: mistakes > 0) {
                        open(LessonPlan.mistakes(chapters, progress: progress), otherwise: "Nothing to fix right now.")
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
                    PracticeRow(title: "Write", subtitle: "Short tasks, checked by Gemini", symbol: "pencil",
                                color: Theme.purple, edge: Theme.purpleEdge) {
                        showWriting = true
                    }
                    PracticeRow(title: "Cyrillic", subtitle: cyrillicSubtitle, symbol: "character.bubble.fill",
                                color: Theme.blue, edge: Theme.blueEdge) {
                        showCyrillic = true
                    }

                    SectionTitle(text: "Games").padding(.top, 14)
                    PracticeRow(title: "Speed round", subtitle: speedSubtitle, symbol: "stopwatch.fill",
                                color: Theme.gold, edge: Theme.goldEdge,
                                badge: progress.counter("speedRounds") == 0 ? "New" : nil) {
                        router.game = .speed
                    }
                    PracticeRow(title: "On, ona, ono", subtitle: genderUnlocked ? "Sort nouns by gender" : "Opens in \(Journey.stop(chapter: 10).town) (EC 10)",
                                symbol: "square.stack.3d.up.fill", color: Theme.red, edge: Theme.redEdge,
                                badge: genderUnlocked && progress.counter("sorted") == 0 ? "New" : nil, enabled: genderUnlocked) {
                        router.game = .sort
                    }

                    grammarSection.padding(.top, 14)

                    SectionTitle(text: "Collections").padding(.top, 14)
                    PracticeRow(title: "Grammar tables", subtitle: "Endings, verbs, word order", symbol: "tablecells.fill",
                                color: Theme.purple, edge: Theme.purpleEdge) {
                        showTables = true
                    }
                    PracticeRow(title: "Guidebook", subtitle: "Every rule, chapter by chapter", symbol: "book.fill",
                                color: Theme.green, edge: Theme.greenEdge) {
                        showGuidebook = true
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
        .sheet(isPresented: $showGuidebook) { GuidebookView(chapters: chapters) }
        .sheet(isPresented: $showTables) { GrammarBookView() }
        .sheet(isPresented: $showAllGrammar) {
            GrammarListView(rows: grammarRows) { point in
                showAllGrammar = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { practise(point) }
            }
        }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) {}
        }
    }

    private var cyrillicSubtitle: String {
        let done = Cyrillic.groups.filter { store.isCyrillicDone($0.id) }.count
        return done == 0 ? "Read Serbian letters" : "\(done) of \(Cyrillic.groups.count) letter groups"
    }

    private var speedSubtitle: String {
        let best = progress.counter("speedBest")
        return best > 0 ? "60 seconds · best \(best)" : "60 seconds, as many as you can"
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

    private var hero: some View {
        let due = LessonPlanner.duePoints(chapters: chapters, memory: progress.memory, now: .now).count
        let weakest = grammarRows.first
        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(due > 0 ? "Smart review" : "Strengthen")
                        .font(Theme.heading(22, relativeTo: .title2))
                        .foregroundStyle(.white)
                    Text(due > 0 ? "\(due) grammar point\(due == 1 ? " is" : "s are") ready to review before you forget."
                         : weakest.map { "Nothing is due. Practise your weakest point: \($0.point.title)." }
                         ?? "Finish your first step and reviews will appear here.")
                        .font(Theme.font(16, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        if due > 0 {
                            open(LessonPlan.review(chapters, progress: progress, vocabulary: content.vocabulary),
                                 otherwise: "Nothing to review right now.")
                        } else if let weakest {
                            practise(weakest.point)
                        }
                    } label: {
                        Text("Start")
                    }
                    .buttonStyle(ChunkyButtonStyle(.white(Theme.blueEdge)))
                    .frame(width: 150)
                    .disabled(due == 0 && weakest == nil)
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

    // MARK: - Grammar strength

    private var grammarRows: [GrammarRow] {
        var rows: [GrammarRow] = []
        for chapter in chapters {
            for point in chapter.grammarPoints where progress.introducedPoints.contains(point.id) {
                rows.append(GrammarRow(point: point, chapter: chapter, strength: progress.strength(of: point.id, now: .now)))
            }
        }
        return rows.sorted { ($0.strength ?? 0) < ($1.strength ?? 0) }
    }

    private var grammarSection: some View {
        let rows = grammarRows
        return VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "Your grammar", trailing: rows.isEmpty ? nil : "Weakest first")
            if rows.isEmpty {
                Text("Grammar you've learned shows up here, with how well you remember it.")
                    .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    .card()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(rows.prefix(4).enumerated()), id: \.element.id) { index, row in
                        Button { practise(row.point) } label: { GrammarStrengthRow(row: row) }
                            .buttonStyle(.plain)
                        if index < min(rows.count, 4) - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
                if rows.count > 4 {
                    Button("See all \(rows.count)") { showAllGrammar = true }
                        .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                }
            }
        }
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

struct GrammarRow: Identifiable {
    var id: String { point.id }
    let point: GrammarPoint
    let chapter: Chapter
    let strength: Double?

    var label: String {
        guard let strength else { return "Not practised" }
        if strength >= 0.85 { return "Fresh" }
        if strength >= 0.6 { return "Fading" }
        return "Rusty"
    }

    var color: Color {
        guard let strength else { return Theme.blue }
        if strength >= 0.85 { return Theme.green }
        if strength >= 0.6 { return Theme.gold }
        return Theme.red
    }

    var textColor: Color {
        guard let strength else { return Theme.blueText }
        if strength >= 0.85 { return Theme.greenText }
        if strength >= 0.6 { return Theme.goldText }
        return Theme.redText
    }
}

struct GrammarStrengthRow: View {
    let row: GrammarRow

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(row.point.title).font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Spacer(minLength: 8)
                    Text(row.label).capsLabel(row.textColor, size: 13)
                }
                QuestBar(value: row.strength ?? 0.04, color: row.color, height: 12)
                Text("\(Journey.stop(chapter: row.chapter.number).town) · EC \(row.chapter.number)")
                    .font(Theme.font(14, .semibold, relativeTo: .caption)).foregroundStyle(Theme.inkSoft)
            }
            Image(systemName: "chevron.right").font(.system(size: 15, weight: .heavy)).foregroundStyle(Theme.muted)
        }
        .padding(14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(row.point.title), \(row.label)")
        .accessibilityHint("Practise this grammar point")
        .accessibilityAddTraits(.isButton)
    }
}

/// Every grammar point you've learned, weakest first.
struct GrammarListView: View {
    let rows: [GrammarRow]
    let practise: (GrammarPoint) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        Button { practise(row.point) } label: { GrammarStrengthRow(row: row) }
                            .buttonStyle(.plain)
                        if index < rows.count - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Your grammar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}
