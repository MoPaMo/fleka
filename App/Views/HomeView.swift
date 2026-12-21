import SwiftUI
import FlekaCore

/// The path: one node per EC chapter, a review card when grammar points are due.
struct HomeView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @State private var activePlan: LessonPlan?
    @State private var pendingPlan: LessonPlan?
    @State private var selected: Chapter?
    @State private var showChecks = false

    private var progress: CourseProgress { store.progress }
    private var dueCount: Int { LessonPlanner.duePoints(chapters: content.chapters, memory: progress.memory, now: .now).count }
    private var currentID: String? {
        let chapters = content.chapters
        for chapter in chapters where progress.isUnlocked(chapter, in: chapters) {
            if progress.level(chapter.id) < LessonPlanner.maxLevel { return chapter.id }
        }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                if dueCount > 0 { reviewCard }
                unitHeader
                ForEach(Array(content.chapters.enumerated()), id: \.element.id) { index, chapter in
                    Button {
                        selected = chapter
                    } label: {
                        PathNode(chapter: chapter, level: progress.level(chapter.id),
                                 unlocked: progress.isUnlocked(chapter, in: content.chapters),
                                 current: chapter.id == currentID)
                    }
                    .buttonStyle(.plain)
                    .offset(x: Self.zigzag(index))
                }
                Button {
                    showChecks = true
                } label: {
                    Label("Voice and speech check", systemImage: "waveform")
                }
                .buttonStyle(ChunkyButtonStyle())
                .padding(.top, 12)
                if let error = content.loadError {
                    Text(error).font(.footnote).foregroundStyle(Theme.red)
                }
            }
            .padding(24)
        }
        .sheet(item: $selected, onDismiss: {
            if let plan = pendingPlan {
                pendingPlan = nil
                activePlan = plan
            }
        }) { chapter in
            ChapterSheet(chapter: chapter, level: progress.level(chapter.id),
                         unlocked: progress.isUnlocked(chapter, in: content.chapters)) { level in
                pendingPlan = .lesson(chapter, level: level, showTip: progress.level(chapter.id) == 0)
                selected = nil
            }
        }
        .fullScreenCover(item: $activePlan) { plan in
            LessonView(plan: plan)
        }
        .sheet(isPresented: $showChecks) {
            ChecksView()
        }
        .onAppear {
            // CI screenshots: -screenshotLesson opens level 1 of the first chapter.
            if ProcessInfo.processInfo.arguments.contains("-screenshotLesson"), let first = content.chapters.first {
                activePlan = .lesson(first, level: 1, showTip: true, seed: 1)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Mascot().frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 2) {
                Text("Bok!").font(Theme.rounded(.title))
                Text("Easy Croatian, chapter by chapter").font(Theme.rounded(.subheadline, .medium)).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Label("\(progress.currentStreak(now: .now))", systemImage: "flame.fill").foregroundStyle(Theme.flame)
                Label("\(progress.xp)", systemImage: "star.fill").foregroundStyle(Theme.sun)
            }
            .font(Theme.rounded(.headline))
        }
    }

    private var reviewCard: some View {
        Button {
            activePlan = LessonPlan.review(content.chapters, memory: progress.memory)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "arrow.triangle.2.circlepath").font(.title2.weight(.bold))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Review").font(Theme.rounded(.title3))
                    Text(dueCount == 1 ? "1 grammar point is due" : "\(dueCount) grammar points are due")
                        .font(Theme.rounded(.subheadline, .medium))
                }
                Spacer()
                Image(systemName: "chevron.right").font(.headline)
            }
            .foregroundStyle(.white)
            .padding(18)
            .background(RoundedRectangle(cornerRadius: 18).fill(Theme.sea))
        }
        .buttonStyle(.plain)
    }

    private var unitHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("UNIT 1").font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white.opacity(0.85))
            Text("First sentences").font(Theme.rounded(.title2)).foregroundStyle(.white)
            Text("EC chapters 1–5").font(Theme.rounded(.subheadline, .medium)).foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 18).fill(Theme.green))
        .padding(.bottom, 8)
    }

    static func zigzag(_ index: Int) -> CGFloat {
        [0, 56, 80, 56, 0, -56, -80, -56][index % 8]
    }
}

struct PathNode: View {
    let chapter: Chapter
    let level: Int
    let unlocked: Bool
    let current: Bool

    private var done: Bool { level >= LessonPlanner.maxLevel }
    private var fill: Color { done ? Theme.sun : unlocked ? Theme.green : Color(.systemGray4) }
    private var edge: Color { done ? Theme.flame : unlocked ? Theme.greenDark : Color(.systemGray3) }

    var body: some View {
        VStack(spacing: 8) {
            if current {
                Text("START")
                    .font(Theme.rounded(.caption, .heavy))
                    .foregroundStyle(Theme.green)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Color(.systemBackground)).shadow(color: .black.opacity(0.12), radius: 3, y: 2))
            }
            ZStack {
                Circle().stroke(Color(.systemGray5), lineWidth: 6).frame(width: 98, height: 98)
                Circle()
                    .trim(from: 0, to: CGFloat(level) / CGFloat(LessonPlanner.maxLevel))
                    .stroke(Theme.sun, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 98, height: 98)
                Circle().fill(edge).frame(width: 76, height: 76).offset(y: 5)
                Circle().fill(fill).frame(width: 76, height: 76)
                Group {
                    if done {
                        Image(systemName: "crown.fill")
                    } else if !unlocked {
                        Image(systemName: "lock.fill")
                    } else {
                        Text("\(chapter.number)")
                    }
                }
                .font(Theme.rounded(.title))
                .foregroundStyle(.white)
            }
            .frame(width: 104, height: 108)
            Text(chapter.title)
                .font(Theme.rounded(.subheadline, .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(unlocked ? .primary : .secondary)
                .frame(width: 180)
        }
    }
}

struct ChapterSheet: View {
    let chapter: Chapter
    let level: Int
    let unlocked: Bool
    let start: (Int) -> Void
    @State private var showTip = false

    private var nextLevel: Int { min(level + 1, LessonPlanner.maxLevel) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(String(format: "EC %02d", chapter.number)).font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                Text(chapter.title).font(Theme.rounded(.title))
                HStack(spacing: 4) {
                    ForEach(1...LessonPlanner.maxLevel, id: \.self) { step in
                        Image(systemName: step <= level ? "star.fill" : "star").foregroundStyle(Theme.sun)
                    }
                    Text(level >= LessonPlanner.maxLevel ? "All levels done" : "Level \(nextLevel) of \(LessonPlanner.maxLevel)")
                        .font(Theme.rounded(.subheadline, .semibold))
                        .foregroundStyle(.secondary)
                        .padding(.leading, 6)
                }
                ForEach(chapter.grammarPoints) { point in
                    Label(point.title, systemImage: "checkmark.seal")
                        .font(Theme.rounded(.subheadline, .medium))
                }
                if !unlocked {
                    Text("Finish level 1 of the chapter before to open this one, or jump ahead now.")
                        .font(Theme.rounded(.footnote, .medium))
                        .foregroundStyle(.secondary)
                }
                Button(level >= LessonPlanner.maxLevel ? "Practise" : "Start level \(nextLevel)") {
                    start(nextLevel)
                }
                .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                .padding(.top, 4)
                HStack {
                    if chapter.tip != nil {
                        Button("Tip card") { showTip = true }
                    }
                    Spacer()
                    if let link = chapter.ecUrl.flatMap(URL.init(string:)) {
                        Link("Read on Easy Croatian", destination: link)
                    }
                }
                .font(Theme.rounded(.subheadline, .semibold))
            }
            .padding(24)
        }
        .presentationDetents([.medium, .large])
        .sheet(isPresented: $showTip) {
            if let tip = chapter.tip {
                TipView(tip: tip, chapter: chapter)
            }
        }
    }
}
