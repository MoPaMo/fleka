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
                    Text(GeminiGrader.hasKey
                         ? "Write a sentence or two. Gemini checks it and explains each mistake."
                         : "Write a sentence or two, then compare with an example. Add a Gemini key in Settings to get every mistake explained.")
                        .font(Theme.rounded(.subheadline, .medium))
                        .foregroundStyle(Theme.inkSoft)
                    ForEach(chapters.reversed()) { chapter in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(Journey.stop(chapter: chapter.number).town) · EC \(chapter.number)")
                                .font(Theme.rounded(.caption, .heavy))
                                .foregroundStyle(Theme.regionColor(chapter.unit))
                            ForEach(chapter.writing ?? []) { prompt in
                                NavigationLink {
                                    WritingView(prompt: prompt, chapter: chapter)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: store.isWritingDone(prompt.id) ? "checkmark.circle.fill" : "pencil.circle.fill")
                                            .font(.title2)
                                            .foregroundStyle(store.isWritingDone(prompt.id) ? Theme.olive : Theme.terracotta)
                                        Text(prompt.task)
                                            .font(Theme.rounded(.body, .semibold))
                                            .foregroundStyle(Theme.ink)
                                            .multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right").foregroundStyle(Theme.inkSoft)
                                    }
                                    .paperCard(padding: 14)
                                }
                                .buttonStyle(PressableStyle())
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.sand.ignoresSafeArea())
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
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(Journey.stop(chapter: chapter.number).town.uppercased()) · EC \(chapter.number)")
                        .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.terracotta)
                    Text(prompt.task).font(Theme.display(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if let hints = prompt.hint, !hints.isEmpty {
                        FlowLayout(spacing: 6) {
                            ForEach(hints, id: \.self) { hint in
                                Text(hint)
                                    .font(Theme.rounded(.subheadline, .semibold))
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(Capsule().fill(Theme.foam))
                                    .foregroundStyle(Theme.sea)
                            }
                        }
                    }
                }
                editor
                if checking {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Fleka is reading your answer…").font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
                    }
                }
                if let failure {
                    Label(failure, systemImage: "exclamationmark.triangle.fill")
                        .font(Theme.rounded(.subheadline, .semibold))
                        .foregroundStyle(Theme.coral)
                }
                if let result { GradeCard(result: result, typed: text) }
                if showExample || result != nil || failure != nil {
                    exampleCard
                }
                if let earned {
                    Label("+\(earned) XP", systemImage: "star.fill")
                        .font(Theme.rounded(.headline)).foregroundStyle(Theme.sunDark)
                }
                Text("What you write is sent to Google Gemini for checking.")
                    .font(Theme.rounded(.caption, .medium)).foregroundStyle(Theme.inkSoft)
            }
            .padding(20)
        }
        .background(Theme.sand.ignoresSafeArea())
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
                    .buttonStyle(OutlineButtonStyle(text: Theme.sea))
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
            .background(Theme.sand)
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
                .font(Theme.rounded(.title3, .medium))
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled()
                .focused($focused)
                .lineLimit(3...8)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(focused ? Theme.sea : Theme.line, lineWidth: 2))
                .disabled(result != nil || checking)
            HStack(spacing: 8) {
                ForEach(["č", "ć", "š", "ž", "đ"], id: \.self) { letter in
                    Button(letter) { text.append(letter) }
                        .font(Theme.rounded(.title3, .semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 46, height: 42)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.paper))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
                        .buttonStyle(.plain)
                }
            }
            .disabled(result != nil || checking)
        }
    }

    private var exampleCard: some View {
        Button {
            speaker.say(prompt.example)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Label("One way to say it", systemImage: "speaker.wave.2.fill")
                    .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                Text(prompt.example).font(Theme.rounded(.title3, .semibold)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
            }
            .paperCard()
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
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: result.isCorrect ? "checkmark.seal.fill" : "pencil.and.outline")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(result.isCorrect ? Theme.olive : Theme.coral)
                Text(result.isCorrect ? "Točno! Well written." : "Almost there")
                    .font(Theme.display(22, relativeTo: .title2))
                    .foregroundStyle(result.isCorrect ? Theme.oliveDark : Theme.coralDark)
            }
            if !result.isCorrect {
                Text(corrected).font(Theme.rounded(.title3, .semibold))
                ForEach(result.errors) { fix in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(fix.wrong).strikethrough().foregroundStyle(Theme.coral)
                            Image(systemName: "arrow.right").font(.caption.weight(.bold)).foregroundStyle(Theme.inkSoft)
                            Text(fix.right).foregroundStyle(Theme.oliveDark)
                        }
                        .font(Theme.rounded(.body, .bold))
                        Text(fix.explanation).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                        Text(fix.category.replacingOccurrences(of: "_", with: " "))
                            .font(Theme.rounded(.caption2, .heavy))
                            .textCase(.uppercase)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(Theme.stone))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .paperCard()
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(result.isCorrect ? Theme.olive : Theme.coral, lineWidth: 2))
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
                piece[AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = Theme.oliveDark
                piece.inlinePresentationIntent = .stronglyEmphasized
            }
            out += piece
            if i < parts.count - 1 { out += AttributedString(" ") }
        }
        return out
    }
}
