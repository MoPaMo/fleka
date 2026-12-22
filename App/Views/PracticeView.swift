import SwiftUI
import FlekaCore

/// Everything outside the journey: reviews, mistakes, mini-games, workouts, writing and grammar strength.
struct PracticeView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var showWriting = ProcessInfo.processInfo.arguments.contains("-screenshotWriting")
    @State private var showGuidebook = false
    @State private var showAllGrammar = false
    @State private var notice: String?

    private var progress: CourseProgress { store.progress }
    private var chapters: [Chapter] { content.chapters }

    private var genderUnlocked: Bool {
        chapters.contains { $0.number >= 10 && progress.level($0.id) > 0 }
    }

    var body: some View {
        VStack(spacing: 0) {
        TabHeader(title: "Practice")
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Keep what you've learned fresh.")
                    .font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                reviewHero
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    let mistakes = progress.mistakes.count
                    PracticeCard(title: "Mistakes", subtitle: mistakes == 0 ? "Nothing to fix" : "\(mistakes) to fix",
                                 icon: "bandage.fill", color: Theme.coralFill, enabled: mistakes > 0) {
                        open(LessonPlan.mistakes(chapters, progress: progress), otherwise: "Nothing to fix right now.")
                    }
                    PracticeCard(title: "Speed round", subtitle: speedSubtitle, icon: "stopwatch.fill", color: Theme.sunDark) {
                        router.game = .speed
                    }
                    PracticeCard(title: "On, ona, ono", subtitle: genderUnlocked ? "Sort nouns by gender" : "Opens in Rijeka (EC 10)",
                                 icon: "square.stack.3d.up.fill", color: Theme.lavenderFill, enabled: genderUnlocked) {
                        router.game = .sort
                    }
                    PracticeCard(title: "Writing", subtitle: "Short tasks, checked by Gemini", icon: "pencil.line",
                                 color: Theme.terracottaFill) {
                        showWriting = true
                    }
                    PracticeCard(title: "Listening", subtitle: Settings.listeningAllowed ? "Ears only" : "Paused for now",
                                 icon: "headphones", color: Theme.seaFill, enabled: Settings.listeningAllowed) {
                        open(LessonPlan.practice(.listening, chapters: chapters, progress: progress),
                             otherwise: "Start a chapter first.")
                    }
                    PracticeCard(title: "Speaking", subtitle: Settings.speakingAllowed ? "Say it out loud" : "Off or paused",
                                 icon: "mic.fill", color: Theme.oliveFill, enabled: Settings.speakingAllowed) {
                        open(LessonPlan.practice(.speaking, chapters: chapters, progress: progress),
                             otherwise: "Speaking items come in each chapter's last step.")
                    }
                }
                grammarSection
                Button { showGuidebook = true } label: {
                    Label("Open the guidebook", systemImage: "book.fill")
                }
                .buttonStyle(OutlineButtonStyle(text: Theme.sea))
            }
            .padding(20)
        }
        }
        .sandBackground()
        .toolbarBackground(Theme.paper, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .sheet(isPresented: $showWriting) { WritingListView() }
        .sheet(isPresented: $showGuidebook) { GuidebookView(chapters: chapters) }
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

    private var speedSubtitle: String {
        let best = progress.counter("speedBest")
        return best > 0 ? "60 seconds · best \(best)" : "60 seconds, as many as you can"
    }

    private func open(_ plan: LessonPlan?, otherwise message: String) {
        if let plan { router.lesson = plan } else { notice = message }
    }

    private func practise(_ point: GrammarPoint) {
        open(LessonPlan.point(point, chapters: chapters, progress: progress, vocabulary: content.vocabulary),
             otherwise: "No practice items for this point yet.")
    }

    // MARK: - Review

    private var reviewHero: some View {
        let due = LessonPlanner.duePoints(chapters: chapters, memory: progress.memory, now: .now).count
        let weakest = grammarRows.first
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Smart review").font(Theme.display(26)).foregroundStyle(.white)
                    Text(due > 0 ? "\(due) grammar point\(due == 1 ? " is" : "s are") ready for review."
                         : weakest != nil ? "Nothing is due. Strengthen your weakest point instead."
                         : "Finish your first step and reviews will appear here.")
                        .font(Theme.rounded(.subheadline, .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white.opacity(0.85))
                    .accessibilityHidden(true)
            }
            Button {
                if due > 0 {
                    open(LessonPlan.review(chapters, progress: progress, vocabulary: content.vocabulary),
                         otherwise: "Nothing to review right now.")
                } else if let weakest {
                    practise(weakest.point)
                }
            } label: {
                Text(due > 0 ? "Start review" : "Practise \(weakest?.point.title ?? "")")
                    .lineLimit(1)
            }
            .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Theme.seaFillEdge, text: Theme.seaFill))
            .disabled(due == 0 && weakest == nil)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.seaFill)
                .overlay(alignment: .bottomLeading) {
                    WaveShape(waves: 3, amplitude: 6).stroke(.white.opacity(0.12), lineWidth: 2)
                        .frame(height: 14).padding(.bottom, 70)
                }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: Theme.seaFillEdge, radius: 0, x: 0, y: 4)
        )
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
            HStack(alignment: .firstTextBaseline) {
                Text("Your grammar").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Spacer()
                if rows.count > 5 {
                    Button("See all \(rows.count)") { showAllGrammar = true }
                        .font(Theme.rounded(.subheadline, .bold))
                }
            }
            Text("Weakest first. Tap one to practise just that.")
                .font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft)
            if rows.isEmpty {
                Text("Grammar you've learned shows up here, with how well you remember it.")
                    .font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                    .paperCard()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(rows.prefix(5).enumerated()), id: \.element.id) { index, row in
                        Button { practise(row.point) } label: { GrammarStrengthRow(row: row) }
                            .buttonStyle(.plain)
                        if index < min(rows.count, 5) - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .paperCard(padding: 4)
            }
        }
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
        guard let strength else { return Theme.sea }
        if strength >= 0.85 { return Theme.olive }
        if strength >= 0.6 { return Theme.sunDark }
        return Theme.coral
    }
}

struct GrammarStrengthRow: View {
    let row: GrammarRow

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(row.point.title).font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text("\(Journey.stop(chapter: row.chapter.number).town) · EC \(row.chapter.number)")
                    .font(Theme.rounded(.caption, .semibold)).foregroundStyle(Theme.inkSoft)
                QuestBar(value: row.strength ?? 0.05, color: row.color, height: 8)
            }
            VStack(alignment: .trailing, spacing: 4) {
                Text(row.label).font(Theme.rounded(.caption, .heavy)).foregroundStyle(row.color)
                Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(Theme.sea)
            }
            .frame(width: 92, alignment: .trailing)
        }
        .padding(12)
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
                .paperCard(padding: 4)
                .padding(20)
            }
            .sandBackground()
            .navigationTitle("Your grammar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}

/// A tile in the practice grid.
struct PracticeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(enabled ? color : Theme.stoneDark))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
                    Text(subtitle).font(Theme.rounded(.caption, .semibold)).foregroundStyle(Theme.inkSoft)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.paper)
                    .shadow(color: Theme.line, radius: 0, x: 0, y: 3)
            )
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
            .opacity(enabled ? 1 : 0.6)
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
