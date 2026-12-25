import SwiftUI
import FlekaCore

/// The grammar book: every table and rule on its own page, whatever chapter you're in.
struct GrammarBookView: View {
    @EnvironmentObject private var content: ContentStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(content.grammar.groups) { group in
                        VStack(alignment: .leading, spacing: 10) {
                            SectionTitle(text: group.title)
                            VStack(spacing: 0) {
                                ForEach(Array(group.topics.enumerated()), id: \.element.id) { index, topic in
                                    NavigationLink { GrammarTopicView(topic: topic) } label: { GrammarTopicRow(topic: topic) }
                                        .buttonStyle(.plain)
                                    if index < group.topics.count - 1 { Divider().overlay(Theme.line) }
                                }
                            }
                            .card(padding: 2)
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Grammar tables")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}

struct GrammarTopicRow: View {
    let topic: GrammarBook.Topic

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(topic.title).font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                Text(topic.subtitle).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .heavy)).foregroundStyle(Theme.muted)
        }
        .padding(14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Links from a lesson card or a chapter's tips to the pages that hold the whole table.
struct GrammarLinks: View {
    let topics: [GrammarBook.Topic]
    @State private var shown: GrammarBook.Topic?

    var body: some View {
        if !topics.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("The whole table").capsLabel(size: 13)
                VStack(spacing: 0) {
                    ForEach(Array(topics.enumerated()), id: \.element.id) { index, topic in
                        Button { shown = topic } label: { GrammarTopicRow(topic: topic) }
                            .buttonStyle(.plain)
                        if index < topics.count - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
            }
            .sheet(item: $shown) { topic in
                NavigationStack {
                    GrammarTopicView(topic: topic)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) { Button("Done") { shown = nil } }
                        }
                }
            }
        }
    }
}

/// One page of the grammar book: tables first, then the rules, then a look at Latin.
struct GrammarTopicView: View {
    let topic: GrammarBook.Topic
    @EnvironmentObject private var content: ContentStore
    @EnvironmentObject private var store: ProgressStore

    /// The furthest chapter you've opened: forms from later ones are grey.
    private var chapter: Int {
        content.chapters.last { store.progress.isUnlocked($0, in: content.chapters) }?.number ?? 1
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(topic.intro, id: \.self) { line in
                    Text(rich(line)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(topic.tables.indices, id: \.self) { index in
                    GrammarTableView(table: topic.tables[index], chapter: chapter)
                }
                if !topic.rules.isEmpty {
                    SectionTitle(text: topic.tables.isEmpty ? "The changes" : "Rules")
                    ForEach(topic.rules.indices, id: \.self) { index in
                        GrammarRuleView(number: index + 1, rule: topic.rules[index], chapter: chapter)
                    }
                }
                if let latin = topic.latin {
                    LatinCard(text: latin)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A table of the grammar book. Tap a form to hear it, or cover the forms and say each one before you look.
struct GrammarTableView: View {
    let table: GrammarBook.Table
    let chapter: Int
    @EnvironmentObject private var speaker: Speaker
    @State private var isCovered = false
    @State private var seen: Set<Int> = []

    private var later: [Int] { table.later(than: chapter) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if table.title != nil || table.drill {
                HStack(alignment: .firstTextBaseline) {
                    if let title = table.title {
                        Text(title).font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                    }
                    Spacer(minLength: 8)
                    if table.drill {
                        Button(isCovered ? "Show all" : "Test me") {
                            Haptics.tap()
                            seen = []
                            isCovered.toggle()
                        }
                        .font(Theme.font(16, .heavy, relativeTo: .subheadline))
                        .foregroundStyle(Theme.blueText)
                        .frame(minHeight: 44)
                        .accessibilityHint(isCovered ? "Uncovers the table" : "Covers the forms, so you can test yourself")
                    }
                }
            }
            if let note = table.note {
                Text(rich(note, style: .subheadline)).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            grid
            if isCovered {
                small("Say the form, then tap to check.")
            } else if !later.isEmpty {
                small("Grey: comes in \(GrammarBook.names(of: later)).")
            }
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var grid: some View {
        Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 6) {
            GridRow {
                ForEach(table.head.indices, id: \.self) { column in
                    Text(table.head[column]).font(Theme.font(15, .heavy, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            ForEach(table.rows.indices, id: \.self) { row in
                line
                GridRow {
                    ForEach(table.rows[row].indices, id: \.self) { column in
                        cell(table.rows[row][column], isLabel: column == 0, number: row * table.head.count + column)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .card(padding: 14)
    }

    /// Runs past the last column; the card's edge cuts it off.
    private var line: some View {
        Rectangle().fill(Theme.line).frame(height: 2).padding(.trailing, -600).gridCellUnsizedAxes(.horizontal)
    }

    @ViewBuilder private func cell(_ cell: GrammarBook.Cell, isLabel: Bool, number: Int) -> some View {
        let isKnown = cell.isKnown(at: chapter)
        let text = Text(rich(cell.t, accent: isKnown ? Theme.blueText : Theme.muted))
            .font(Theme.font(17, isLabel ? .bold : .medium, relativeTo: .body))
            .foregroundStyle(isKnown ? Theme.ink : Theme.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 32, alignment: .leading)
        if isLabel && table.drill {
            text
        } else if isCovered && isKnown && !seen.contains(number) {
            Button {
                Haptics.tap()
                seen.insert(number)
            } label: {
                text.hidden()
                    .frame(minWidth: 44, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.stone))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Covered")
            .accessibilityHint("Shows the form")
        } else if table.drill, let spoken = cell.spoken {
            Button { speaker.say(spoken) } label: { text }
                .buttonStyle(.plain)
                .accessibilityHint("Says it")
        } else {
            text
        }
    }
}

/// A numbered rule with examples you can tap to hear.
struct GrammarRuleView: View {
    let number: Int
    let rule: GrammarBook.Rule
    let chapter: Int
    @EnvironmentObject private var speaker: Speaker

    var body: some View {
        let isKnown = rule.isKnown(at: chapter)
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)").font(Theme.font(17, .heavy, relativeTo: .body)).foregroundStyle(isKnown ? Theme.blueText : Theme.muted)
                .frame(minWidth: 18, alignment: .leading)
            VStack(alignment: .leading, spacing: 8) {
                Text(rich(rule.text)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(rule.examples.indices, id: \.self) { index in
                    let example = rule.examples[index]
                    Button { speaker.say(example.hr.replacingOccurrences(of: " – ", with: ", ")) } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(example.hr).font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                            Text(example.en).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Says it")
                }
                if !isKnown, let ec = rule.ec {
                    Text("Comes in \(GrammarBook.names(of: [ec])).").font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                }
            }
        }
        .card()
    }
}

/// How Latin does it, for anyone who had it at school.
struct LatinCard: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("If you know Latin").capsLabel(Theme.purpleText, size: 13)
            Text(rich(text, accent: Theme.ink)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
