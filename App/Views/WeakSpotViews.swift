import SwiftUI
import FlekaCore

extension WeakSpot {
    /// "5 of 8 wrong", or "3 wrong, 2 skipped, of 8".
    var scoreText: String {
        gaveUp == 0 ? "\(wrong) of \(total) wrong" : "\(wrong) wrong, \(gaveUp) skipped, of \(total)"
    }

    /// Where the errors happen, as advice on what to practise.
    var modeText: String {
        if errorModes == [.choose] { return "It happens when you pick between forms." }
        if errorModes == [.listen] { return "It happens when you listen." }
        if errorModes == [.type] { return "It happens when you write the sentence yourself, so practice leans on typing." }
        if errorModes.contains(.type) { return "It happens when you pick and when you write." }
        return "It happens when you put sentences together."
    }
}

/// A weak spot in the list: title, score, and three pips towards fixing it.
struct WeakSpotRow: View {
    let spot: WeakSpot
    let info: SpotInfo

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Text(info.title).font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 10) {
                    Text(spot.scoreText).font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.redText)
                    Spacer(minLength: 4)
                    FixPips(right: spot.fix.right)
                }
            }
            Image(systemName: "chevron.right").font(.system(size: 15, weight: .heavy)).foregroundStyle(Theme.muted)
        }
        .padding(14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(info.title), \(spot.scoreText), \(spot.fix.right) of \(WeakSpot.rightsToFix) steps to fix it")
        .accessibilityHint("Shows your errors and practice")
        .accessibilityAddTraits(.isButton)
    }
}

struct FixPips: View {
    let right: Int
    var size: CGFloat = 12

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<WeakSpot.rightsToFix, id: \.self) { i in
                Circle().fill(i < right ? Theme.green : Theme.stone).frame(width: size, height: size)
            }
        }
        .accessibilityHidden(true)
    }
}

/// The weak spots in Practice: the three worst, or what Fleka is looking for.
struct WeakSpotsSection: View {
    let spots: [WeakSpot]
    let chapters: [Chapter]
    let open: (WeakSpot) -> Void
    @State private var showAll = false

    var body: some View {
        let known = spots.compactMap { spot in SpotInfo(key: spot.key, chapters: chapters).map { (spot: spot, info: $0) } }
        let shown = showAll ? known : Array(known.prefix(3))
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "Weak spots", trailing: known.isEmpty ? nil : "\(known.count) to fix")
            if known.isEmpty {
                Text("None right now. When you keep making the same kind of mistake, it lands here with practice made for it.")
                    .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .card()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(shown.enumerated()), id: \.element.spot.id) { index, item in
                        Button {
                            Haptics.tap()
                            open(item.spot)
                        } label: { WeakSpotRow(spot: item.spot, info: item.info) }
                            .buttonStyle(.plain)
                        if index < shown.count - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
                if known.count > 3 && !showAll {
                    Button("See all \(known.count)") { withAnimation { showAll = true } }
                        .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                }
            }
        }
    }
}

/// One weak spot: the rule, your own errors, what fixes it, and a button to practise.
struct WeakSpotSheet: View {
    let spot: WeakSpot
    let info: SpotInfo
    let errors: [ErrorEntry]
    let sentence: (String) -> Sentence?
    let practise: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(info.title).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !info.rule.isEmpty {
                        Text(rich(info.rule, style: .body)).font(Theme.font(18, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(spot.scoreText).font(Theme.heading(20, relativeTo: .title3)).foregroundStyle(Theme.redText)
                        Text(spot.modeText).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                        if let other = spot.confusedWith.flatMap({ Skill.with(id: $0) }) {
                            Text(other.id == "nom" ? "You mostly use the dictionary form instead."
                                 : "You mostly mix it up with “\(other.title)”.").font(Theme.font(16, .medium, relativeTo: .subheadline))
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    if !errors.isEmpty {
                        SectionTitle(text: "Your mistakes")
                        ErrorList(errors: errors, sentence: sentence)
                    }
                    SectionTitle(text: "To fix it")
                    FixChecklist(spot: spot)
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Weak spot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button("Practise", action: practise)
                    .buttonStyle(ChunkyButtonStyle())
                    .padding(20)
                    .background(Theme.bg)
            }
        }
    }
}

struct FixChecklist: View {
    let spot: WeakSpot

    var body: some View {
        let fix = spot.fix
        VStack(alignment: .leading, spacing: 14) {
            line(fix.right >= WeakSpot.rightsToFix, "3 different sentences right in a row", "\(fix.right) of \(WeakSpot.rightsToFix)")
            line(fix.days >= WeakSpot.daysToFix, "On 2 different days", "\(fix.days) of \(WeakSpot.daysToFix)")
            if spot.errorModes.contains(.type) || spot.errorModes.contains(.build) {
                line(!fix.needsTyping, spot.errorModes.contains(.type) ? "At least one of them typed" : "At least one of them built or typed", nil)
            }
        }
        .card()
    }

    private func line(_ done: Bool, _ text: String, _ count: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 22, weight: .bold)).foregroundStyle(done ? Theme.green : Theme.muted)
            Text(text).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let count {
                Text(count).font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(done ? "done" : "not yet")
    }
}

/// What you wrote and what it should have been.
struct ErrorList: View {
    let errors: [ErrorEntry]
    let sentence: (String) -> Sentence?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(errors.enumerated()), id: \.offset) { index, entry in
                VStack(alignment: .leading, spacing: 5) {
                    pair(entry.finding)
                    if let source = sentence(entry.sentence) {
                        Text(source.hr).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                        Text(source.en).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .accessibilityElement(children: .combine)
                if index < errors.count - 1 { Divider().overlay(Theme.line) }
            }
        }
        .card(padding: 2)
    }

    @ViewBuilder private func pair(_ finding: Finding) -> some View {
        switch finding.cause {
        case .gaveUp:
            Text("You didn't know this one").foregroundStyle(Theme.redText).font(font)
        case .meaning, .unclear, .order:
            if let typed = finding.typed { Text("You: \(typed)").foregroundStyle(Theme.redText).font(font) }
        case .overlooked:
            Text("You missed that \(finding.typed ?? "") should be \(finding.expected ?? "")").foregroundStyle(Theme.redText).font(font)
        default:
            if let typed = finding.typed, let expected = finding.expected {
                HStack(spacing: 8) {
                    Text(typed).strikethrough().foregroundStyle(Theme.redText)
                    Image(systemName: "arrow.right").font(.system(size: 13, weight: .heavy)).foregroundStyle(Theme.muted)
                        .accessibilityLabel("should be")
                    Text(expected).foregroundStyle(Theme.greenText)
                }
                .font(font)
            } else if let expected = finding.expected {
                Text("Missing: \(expected)").foregroundStyle(Theme.redText).font(font)
            } else if let typed = finding.typed {
                Text("Not needed: \(typed)").foregroundStyle(Theme.redText).font(font)
            }
        }
    }

    private var font: Font { Theme.font(17, .heavy, relativeTo: .headline) }
}

/// Before weak-spot practice: the rule in short, and what went wrong last time.
struct SpotReminder: View {
    let info: SpotInfo
    let errors: [ErrorEntry]
    let sentence: (String) -> Sentence?
    let done: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Tag(text: "Remember", symbol: "scope", color: Theme.orangeText)
                    Text(info.title).font(Theme.heading(26, relativeTo: .title2)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !info.rule.isEmpty {
                        Text(rich(info.rule, style: .title3)).font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !errors.isEmpty {
                        Text("Last time").capsLabel(Theme.inkSoft, size: 14).padding(.top, 4)
                        ErrorList(errors: errors, sentence: sentence)
                    }
                }
                .padding(20)
            }
            Button("Let's practise", action: done)
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
    }
}

/// After a lesson: weak spots fixed, practised or newly noticed.
struct SpotsPage: View {
    let fixed: [String]
    let found: [String]
    let practised: WeakSpot?
    /// What a session on all weak spots practised.
    var mixed: [WeakSpot] = []
    let chapters: [Chapter]

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 10)
            Mascot(mood: fixed.isEmpty ? .happy : .love).frame(height: 170)
            Text(title).font(Theme.heading(30, relativeTo: .title)).foregroundStyle(fixed.isEmpty ? Theme.orangeText : Theme.greenText)
                .multilineTextAlignment(.center)
            ForEach(fixed, id: \.self) { key in
                Label(name(key), systemImage: "checkmark.circle.fill")
                    .font(Theme.font(19, .heavy, relativeTo: .headline)).foregroundStyle(Theme.greenText)
            }
            if let practised {
                Text(name(practised.key)).font(Theme.font(19, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                FixChecklist(spot: practised)
                if practised.fix.right >= WeakSpot.rightsToFix && practised.fix.days < WeakSpot.daysToFix {
                    note("One more right answer on another day and it's fixed.")
                }
            }
            if !mixed.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(mixed) { spot in
                        HStack(spacing: 12) {
                            Text(name(spot.key)).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 4)
                            FixPips(right: spot.fix.right)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(name(spot.key)), \(spot.fix.right) of \(WeakSpot.rightsToFix) steps to fix it")
                    }
                }
                .card()
                if mixed.contains(where: { $0.fix.right >= WeakSpot.rightsToFix && $0.fix.days < WeakSpot.daysToFix }) {
                    note("Three green dots: one more right answer on another day and it's fixed.")
                }
            }
            if !found.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(found, id: \.self) { key in
                        Label(name(key), systemImage: "scope").font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                    }
                }
                .card()
                note("The same mistake keeps coming up. Practice → Weak spots has exercises for it.")
            }
            Spacer(minLength: 10)
        }
        .onAppear { if !fixed.isEmpty { Haptics.success() } }
    }

    private var title: String {
        if !fixed.isEmpty { return fixed.count == 1 ? "Weak spot fixed!" : "\(fixed.count) weak spots fixed!" }
        let spots = mixed + (practised.map { [$0] } ?? [])
        guard !spots.isEmpty else { return "Fleka noticed a pattern" }
        return spots.contains { $0.fix.right > 0 } ? "Getting stronger" : "Keep at it"
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    private func name(_ key: String) -> String { SpotInfo(key: key, chapters: chapters)?.title ?? "Weak spot" }
}
