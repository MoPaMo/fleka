import SwiftUI
import FlekaCore

/// The words you tapped in lessons, the ones you keep needing first: to practise here, or to take along to Anki.
struct WordsView: View {
    let words: [LookedUpWord]
    let practise: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let weak = words.filter(\.lookup.isWeak), once = words.filter { !$0.lookup.isWeak }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if !weak.isEmpty { group("You keep looking these up", weak) }
                    if !once.isEmpty { group("Looked up on one day", once) }
                    Text("A word leaves this list once you've got it right on two days without looking.")
                        .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Your words")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    // Tab-separated, which Anki imports as it is.
                    ShareLink(item: CourseProgress.ankiText(weak.isEmpty ? once : weak)) {
                        Label("For Anki", systemImage: "square.and.arrow.up").labelStyle(.titleAndIcon)
                    }
                }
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

    private func group(_ title: String, _ list: [LookedUpWord]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: title)
            VStack(spacing: 0) {
                ForEach(Array(list.enumerated()), id: \.element.id) { index, item in
                    row(item)
                    if index < list.count - 1 { Divider().overlay(Theme.line) }
                }
            }
            .card(padding: 2)
        }
    }

    private func row(_ item: LookedUpWord) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.word.entry).font(Theme.font(18, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                Text(item.word.en).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
            if item.lookup.isWeak {
                Text("\(item.lookup.days.count) days").font(Theme.font(15, .bold, relativeTo: .footnote)).foregroundStyle(Theme.orangeText)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
