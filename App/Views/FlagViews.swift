import SwiftUI
import FlekaCore

/// The little flag in the feedback panel: "something is wrong with this item".
struct FlagButton: View {
    @ObservedObject var model: LessonModel
    let color: Color
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var content: ContentStore
    @State private var asking = false

    var body: some View {
        Button {
            Haptics.tap()
            asking = true
        } label: {
            Image(systemName: model.isCurrentFlagged ? "flag.fill" : "flag")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
        }
        .disabled(model.isCurrentFlagged)
        .accessibilityLabel(model.isCurrentFlagged ? "Flagged" : "Report a problem")
        .sheet(isPresented: $asking) {
            FlagSheet(canContest: model.canContest) { reason, note in
                asking = false
                send(reason, note)
            }
            .presentationDetents([.fraction(0.74), .large])
        }
        .onAppear {
            // CI screenshots: -showFlag opens the sheet, -sendFlag flags the item.
            let arguments = ProcessInfo.processInfo.arguments
            guard arguments.contains("-showFlag") || arguments.contains("-sendFlag") else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                if arguments.contains("-showFlag") { asking = true } else { send(.answer, "") }
            }
        }
    }

    private func send(_ reason: ItemFlag.Reason, _ note: String) {
        guard let flag = model.flagCurrent(reason, note: note) else { return }
        store.add(flag: flag)
        content.hide(store.progress.flags)
        Haptics.success()
        AccessibilityNotification.Announcement(FlagButton.thanks).post()
    }

    static let thanks = "Flagged. It doesn't count, and it stays out of practice for now."
}

struct FlagSheet: View {
    let canContest: Bool
    let send: (ItemFlag.Reason, String) -> Void
    @State private var reason: ItemFlag.Reason?
    @State private var note = ""

    private var reasons: [ItemFlag.Reason] {
        canContest ? [.answer, .croatian, .english, .other] : [.croatian, .english, .other]
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("What's wrong?").font(Theme.heading(26, relativeTo: .title2)).foregroundStyle(Theme.ink)
                        .padding(.bottom, 4)
                    ForEach(reasons, id: \.self) { item in
                        OptionCard(selected: reason == item) {
                            reason = item
                        } label: {
                            Text(item.title).font(Theme.font(17, .bold, relativeTo: .headline))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    TextField("Add a note (optional)", text: $note, axis: .vertical)
                        .font(Theme.font(17, .medium, relativeTo: .body))
                        .lineLimit(1...4)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
                    Text("It won't count against you, and it stays out of practice until an update fixes it.")
                        .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
                .padding(.top, 8)
            }
            Button("Flag it") { if let reason { send(reason, note) } }
                .buttonStyle(ChunkyButtonStyle())
                .disabled(reason == nil)
                .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}

/// Everything you flagged, to share for fixing or put back into practice.
struct FlagsView: View {
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var content: ContentStore

    var body: some View {
        let flags = store.progress.flags.sorted { $0.date > $1.date }
        let open = flags.filter { !$0.isFixed(in: content.allChapters, lexicon: content.analyzer.lexicon) }
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if flags.isEmpty {
                    SpeakerLine(cast: .fleka, height: 140) {
                        Text("Nothing flagged. If a sentence looks wrong, tap the flag next to the result.")
                            .font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    ForEach(flags) { flag in
                        row(flag, fixed: !open.contains(flag))
                    }
                    if !open.isEmpty {
                        ShareLink(item: CourseProgress.report(open)) {
                            Label("Share the list", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(ChunkyButtonStyle())
                        .padding(.top, 6)
                        Text("Paste it into the chat where Fleka gets built, and it can be fixed in the next update.")
                            .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                    }
                }
            }
            .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Flagged items")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ flag: ItemFlag, fixed: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(fixed ? "Fixed, back in practice" : flag.reason.title).capsLabel(fixed ? Theme.greenText : Theme.orangeText, size: 13)
            Text(flag.hr).font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
            Text(flag.en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            if let typed = flag.typed, flag.reason == .answer {
                Text("Your answer: \(typed)").font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
            }
            if !flag.note.isEmpty {
                Text("“\(flag.note)”").font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
            }
            Button(fixed ? "Remove from this list" : "Take the flag back") {
                Haptics.tap()
                withAnimation { store.removeFlag(flag.exercise) }
                content.hide(store.progress.flags)
            }
            .font(Theme.font(15, .heavy, relativeTo: .subheadline)).foregroundStyle(Theme.blueText)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
