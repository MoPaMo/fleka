import SwiftUI
import FlekaCore

/// "Explain my mistake", under a wrong answer. Only with a Gemini key, and where there's something to explain.
struct ExplainButton: View {
    @ObservedObject var model: LessonModel
    @State private var mistake: Mistake?

    var body: some View {
        if GeminiGrader.hasKey || ProcessInfo.processInfo.arguments.contains("-explainDemo"), let current = model.mistake {
            Button {
                Haptics.tap()
                mistake = current
            } label: {
                Label(current.answer == nil ? "Explain the answer" : "Explain my mistake", systemImage: "sparkles")
            }
            .buttonStyle(OutlineButtonStyle(text: Theme.redText))
            .sheet(item: $mistake) { mistake in
                ExplainSheet(mistake: mistake, model: model)
                    .presentationDetents([.medium, .large])
            }
            .onAppear {
                // CI screenshots: -explainDemo opens an explanation that didn't come from Gemini.
                guard ProcessInfo.processInfo.arguments.contains("-explainDemo") else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { mistake = current }
            }
        }
    }
}

/// What Gemini says about your mistake. The rule and the examples below it come from the course.
struct ExplainSheet: View {
    let mistake: Mistake
    @ObservedObject var model: LessonModel
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var content: ContentStore
    @Environment(\.dismiss) private var dismiss
    @State private var explanation: Explanation?
    @State private var failure: String?
    @State private var reporting = false
    @State private var reported = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    answers
                    if let explanation {
                        SpeakerLine(cast: .fleka, height: 120) {
                            Text(rich(explanation.alsoRight ? ExplainSheet.alsoRight : explanation.why, style: .body))
                                .font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if explanation.alsoRight {
                            contest
                        } else {
                            rule
                            source
                        }
                    } else if let failure {
                        Label(failure, systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.redText)
                            .fixedSize(horizontal: false, vertical: true)
                        Button("Try again") { Task { await load() } }
                            .buttonStyle(OutlineButtonStyle())
                    } else {
                        ReadingLine()
                    }
                }
                .padding(20)
                .padding(.top, 8)
            }
            Button("Got it") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .task { await load() }
        .sheet(isPresented: $reporting) {
            FlagSheet(reasons: [.explanation]) { _, note in
                reporting = false
                guard let explanation, let flag = model.report(explanation.why, by: .gemini, note: note) else { return }
                store.add(flag: flag)
                reported = true
                Haptics.success()
            }
            .presentationDetents([.medium, .large])
        }
    }

    private var answers: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let answer = mistake.answer { row("Your answer", answer, explanation?.alsoRight == true ? Theme.inkSoft : Theme.redText) }
            row(mistake.answer == nil ? "The answer" : explanation?.alsoRight == true ? "Fleka's answer" : "Right", mistake.right[0], Theme.greenText)
        }
        .card()
    }

    private func row(_ title: String, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).capsLabel(color, size: 12)
            Text(text).font(Theme.font(18, .bold, relativeTo: .headline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private static let alsoRight = "Gemini thinks that your answer is right, too. It just isn't on my list. What do you think?"

    /// Then the question shouldn't count against you. Gemini can be wrong, so you decide.
    @ViewBuilder private var contest: some View {
        if model.isCurrentFlagged {
            Text(FlagButton.thanks).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } else if model.canContest {
            Button("My answer should count") {
                guard let flag = model.flagCurrent(.answer, note: "Gemini thinks so, too.") else { return }
                store.add(flag: flag)
                content.hide(store.progress.flags)
                Haptics.success()
            }
            .buttonStyle(OutlineButtonStyle(text: Theme.greenText))
        }
    }

    /// The rule in the course's words, and two of its sentences.
    @ViewBuilder private var rule: some View {
        let examples = model.sameRule
        if let rule = mistake.rule {
            VStack(alignment: .leading, spacing: 8) {
                Text("The rule").capsLabel(Theme.inkSoft, size: 13)
                Text(rich(rule, style: .body)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !examples.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(examples) { example in
                            ExampleRow(sentence: example)
                            if example != examples.last { Divider().overlay(Theme.line) }
                        }
                    }
                    .card(padding: 4)
                }
            }
        }
    }

    private var source: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Gemini wrote the explanation, so it can be wrong. The right answer and the rule come from the course.")
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            ReportLink(reported: reported) { reporting = true }
        }
        .font(Theme.font(14, .medium, relativeTo: .footnote))
    }

    private func load() async {
        if let known = model.explanation(for: mistake) { return explanation = known }
        failure = nil
        if ProcessInfo.processInfo.arguments.contains("-explainDemo") {
            return explanation = Explanation(why: "**Jabuka** is the one who does something, so your sentence has the apple eating. "
                                             + "What gets eaten ends in **-u**: jabuk**u**. Ask yourself *whom or what?*")
        }
        do {
            let answer = try await GeminiGrader.explain(mistake)
            model.keep(answer, for: mistake)
            explanation = answer
            AccessibilityNotification.Announcement(answer.alsoRight ? ExplainSheet.alsoRight
                                                   : answer.why.replacingOccurrences(of: "*", with: "")).post()
        } catch is CancellationError {
            return
        } catch {
            failure = (error as? GraderError)?.errorDescription ?? error.localizedDescription
        }
    }
}

/// A small link under an explanation: "Report a wrong explanation".
struct ReportLink: View {
    let reported: Bool
    let report: () -> Void

    var body: some View {
        if reported {
            Label("Reported. Find it under Settings → Flagged items.", systemImage: "flag.fill")
                .font(Theme.font(14, .bold, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Button {
                Haptics.tap()
                report()
            } label: {
                Label("Report a wrong explanation", systemImage: "flag")
                    .font(Theme.font(14, .bold, relativeTo: .footnote)).foregroundStyle(Theme.blueText)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
