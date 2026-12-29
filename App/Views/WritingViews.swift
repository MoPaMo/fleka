import SwiftUI
import FlekaCore

/// The writing tasks of every chapter you've started. Each opens as a chat with Grandma (`YourTurnView`), as at the end of a chapter.
struct WritingListView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var plan: LessonPlan?

    private var chapters: [Chapter] {
        let open = content.chapters.filter { store.progress.level($0.id) > 0 && !($0.writing ?? []).isEmpty }
        return open.isEmpty ? Array(content.chapters.prefix(1)) : open
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SpeakerLine(cast: .baka, height: 140) {
                        Text(GeminiGrader.hasKey
                             ? "Pick a task and write a sentence or two. Gemini explains each mistake, and Grandma answers."
                             : "Write a sentence or two, then compare with an example. Add a Gemini key in Settings to get every mistake explained.")
                            .font(Theme.font(16, .medium, relativeTo: .subheadline))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(chapters.reversed()) { chapter in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(Journey.stop(chapter: chapter.number).town) · EC \(chapter.number)")
                                .capsLabel(Theme.unitText(chapter.unit), size: 14)
                            ForEach(chapter.writing ?? []) { prompt in
                                Button {
                                    plan = .writing(prompt, in: chapter, chapters: content.chapters)
                                } label: {
                                    HStack(spacing: 14) {
                                        IconBadge(symbol: store.isWritingDone(prompt.id) ? "checkmark" : "pencil",
                                                  color: store.isWritingDone(prompt.id) ? Theme.green : Theme.purple,
                                                  edge: store.isWritingDone(prompt.id) ? Theme.greenEdge : Theme.purpleEdge, size: 44)
                                        Text(prompt.task)
                                            .font(Theme.font(17, .bold, relativeTo: .body))
                                            .foregroundStyle(Theme.ink)
                                            .multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right").font(.system(size: 15, weight: .heavy)).foregroundStyle(Theme.muted)
                                    }
                                    .card(padding: 14)
                                }
                                .buttonStyle(PressableStyle())
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Writing")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .fullScreenCover(item: $plan) { plan in
            LessonView(plan: plan, vocabulary: content.vocabulary, progress: store.progress)
        }
    }
}

/// Gemini's verdict: the corrected text with changes in colour, and one line per mistake.
struct GradeCard: View {
    let result: GradeResult
    let typed: String
    let task: WritingPrompt
    @EnvironmentObject private var speaker: Speaker
    @EnvironmentObject private var store: ProgressStore
    @State private var reporting = false
    @State private var reported = false

    var body: some View {
        let accent = result.isCorrect ? Theme.greenText : Theme.redText
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: result.isCorrect ? "checkmark" : "pencil")
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(result.isCorrect ? Theme.onGreen : Color.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(result.isCorrect ? Theme.green : Theme.red))
                Text(result.isCorrect ? "Točno! Well written." : "Almost there")
                    .font(Theme.heading(22, relativeTo: .title2))
                    .foregroundStyle(accent)
            }
            if !result.isCorrect {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    SpeakerGlyph(size: 20) { speaker.say(result.corrected) }
                    Text(corrected).font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(result.errors) { fix in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(fix.wrong).strikethrough().foregroundStyle(Theme.redText)
                            Image(systemName: "arrow.right").font(.caption.weight(.bold)).foregroundStyle(Theme.inkSoft)
                            Text(fix.right).foregroundStyle(Theme.greenText)
                        }
                        .font(Theme.font(17, .bold, relativeTo: .body))
                        Text(fix.explanation).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                        Text(fix.category.replacingOccurrences(of: "_", with: " "))
                            .capsLabel(Theme.inkSoft, size: 11)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(Theme.bg.opacity(0.6)))
                    }
                    .accessibilityElement(children: .combine)
                }
                ReportLink(reported: reported) { reporting = true }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(result.isCorrect ? Theme.greenTint : Theme.redTint))
        .sheet(isPresented: $reporting) {
            FlagSheet(reasons: [.explanation]) { _, note in
                reporting = false
                let said = result.errors.map { "\($0.wrong) → \($0.right): \($0.explanation)" }.joined(separator: " ")
                store.add(flag: ItemFlag(task: task, typed: typed, corrected: result.corrected, explanation: said, note: note, date: .now,
                                         version: SettingsView.version))
                reported = true
                Haptics.success()
            }
            .presentationDetents([.medium, .large])
        }
    }

    /// The corrected answer, with words that aren't in yours in bold olive.
    private var corrected: AttributedString {
        let have = Set(Normalizer.foldedTokens(typed))
        var out = AttributedString()
        let parts = result.corrected.split(separator: " ")
        for (i, part) in parts.enumerated() {
            var piece = AttributedString(String(part))
            let token = Normalizer.folded(String(part))
            if !token.isEmpty && !have.contains(token) {
                piece[AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = Theme.greenText
                piece.inlinePresentationIntent = .stronglyEmphasized
            }
            out += piece
            if i < parts.count - 1 { out += AttributedString(" ") }
        }
        return out
    }
}
