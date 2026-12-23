import SwiftUI
import FlekaCore

/// Short writing tasks per chapter. Gemini checks them when you've added a key; otherwise you compare
/// with an example answer.
struct WritingListView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss

    private var chapters: [Chapter] {
        let open = content.chapters.filter { store.progress.level($0.id) > 0 && !($0.writing ?? []).isEmpty }
        return open.isEmpty ? Array(content.chapters.prefix(1)) : open
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SpeakerLine(cast: .ana, height: 140) {
                        Text(GeminiGrader.hasKey
                             ? "Write a sentence or two. Gemini checks it and explains each mistake."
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
                                NavigationLink {
                                    WritingView(prompt: prompt, chapter: chapter)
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
            .navigationDestination(isPresented: .constant(ProcessInfo.processInfo.arguments.contains("-writingDemo"))) {
                if let chapter = chapters.last, let prompt = chapter.writing?.first {
                    WritingView(prompt: prompt, chapter: chapter)
                }
            }
        }
    }
}

struct WritingView: View {
    let prompt: WritingPrompt
    let chapter: Chapter
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var speaker: Speaker
    @State private var text = ""
    @State private var checking = false
    @State private var result: GradeResult?
    @State private var failure: String?
    @State private var showExample = false
    @State private var earned: Int?
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("\(Journey.stop(chapter: chapter.number).town) · EC \(chapter.number)")
                        .capsLabel(Theme.unitText(chapter.unit), size: 14)
                    ExerciseTitle(title: "Write in Croatian")
                    SpeakerLine(cast: Cast.pick(prompt.id), mood: checking ? .thinking : result?.isCorrect == true ? .happy : .neutral) {
                        Text(prompt.task)
                            .font(Theme.font(19, .medium, relativeTo: .title3))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let hints = prompt.hint, !hints.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(hints, id: \.self) { hint in
                                Text(hint)
                                    .font(Theme.font(15, .bold, relativeTo: .subheadline))
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(Capsule().fill(Theme.blueTint))
                                    .foregroundStyle(Theme.blueText)
                            }
                        }
                    }
                }
                editor
                if checking {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Fleka is reading your answer…").font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                }
                if let failure {
                    Label(failure, systemImage: "exclamationmark.triangle.fill")
                        .font(Theme.font(16, .semibold, relativeTo: .subheadline))
                        .foregroundStyle(Theme.redText)
                }
                if let result { GradeCard(result: result, typed: text) }
                if showExample || result != nil || failure != nil {
                    exampleCard
                }
                if let earned {
                    Label("+\(earned) XP", systemImage: "bolt.fill")
                        .font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.goldText)
                }
                Text("What you write is sent to Google Gemini for checking.")
                    .font(Theme.font(13, .medium, relativeTo: .caption)).foregroundStyle(Theme.muted)
            }
            .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Write")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                if result != nil || showExample {
                    Button("Try again") {
                        result = nil
                        failure = nil
                        showExample = false
                        focused = true
                    }
                    .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                } else if GeminiGrader.hasKey {
                    Button("Check") { Task { await check() } }
                        .buttonStyle(ChunkyButtonStyle())
                        .disabled(trimmed.isEmpty || checking)
                } else {
                    Button("Compare with the example") { compare() }
                        .buttonStyle(ChunkyButtonStyle())
                        .disabled(trimmed.isEmpty)
                }
            }
            .padding(20)
            .background(Theme.bg)
        }
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-writingDemo") {
                text = "Danas sam umorna. Ja nisam gladan."
                result = GradeResult(isCorrect: false, corrected: "Danas sam umorna. Nisam gladna.",
                                     errors: [.init(wrong: "Ja nisam gladan", right: "Nisam gladna", category: "agreement",
                                                    explanation: "Match umorna: a woman says gladna. Ja is usually left out.")])
                earned = 3
            }
        }
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Write in Croatian", text: $text, axis: .vertical)
                .font(Theme.font(19, .medium, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled()
                .focused($focused)
                .lineLimit(3...8)
                .padding(16)
                .frame(minHeight: 120, alignment: .topLeading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(focused ? Theme.blue : Theme.line, lineWidth: 2))
                .disabled(result != nil || checking)
            DiacriticKeys { letter in text.append(letter) }
                .disabled(result != nil || checking)
        }
    }

    private var exampleCard: some View {
        Button {
            speaker.say(prompt.example)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Label("One way to say it", systemImage: "speaker.wave.2.fill")
                    .capsLabel(Theme.blueText, size: 13)
                Text(prompt.example).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
            }
            .card()
        }
        .buttonStyle(.plain)
    }

    private func check() async {
        focused = false
        checking = true
        failure = nil
        defer { checking = false }
        do {
            let graded = try await GeminiGrader.grade(trimmed, task: prompt.task, chapter: chapter.number)
            result = graded
            book(xp: graded.isCorrect ? 5 : 3)
            store.fileWriting(graded.errors, prompt: prompt.id, analyzer: content.analyzer)
            if graded.isCorrect {
                SoundFX.shared.play(.correct)
                Haptics.success()
            } else {
                SoundFX.shared.play(.wrong)
            }
            AccessibilityNotification.Announcement(graded.isCorrect ? "Correct" : "\(graded.errors.count) things to fix").post()
        } catch {
            failure = (error as? GraderError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func compare() {
        focused = false
        showExample = true
        book(xp: 2)
    }

    /// The first answer to each task counts for XP, streak and the Pen pal badge.
    private func book(xp: Int) {
        guard earned == nil else { return }
        let first = !store.isWritingDone(prompt.id)
        let outcome = store.finishActivity(.writing, score: 1, xp: first ? xp : 1)
        store.markWritingDone(prompt.id)
        earned = outcome.xp
    }
}

/// Gemini's verdict: the corrected text with changes in colour, and one line per mistake.
struct GradeCard: View {
    let result: GradeResult
    let typed: String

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
                Text(corrected).font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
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
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(result.isCorrect ? Theme.greenTint : Theme.redTint))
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
