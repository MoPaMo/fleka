import SwiftUI
import FlekaCore

/// All the grammar in one place: the rules you've learned by how well they stick, every table by topic, every card by chapter.
struct GrammarBookView: View {
    enum Section: String, CaseIterable, Identifiable {
        case weakest = "Weakest", topics = "Tables", chapters = "Chapters"
        var id: String { rawValue }
    }

    @EnvironmentObject private var content: ContentStore
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var router: AppRouter
    @Environment(\.dismiss) private var dismiss
    @State private var section: Section
    @State private var notice: String?
    /// Where the chapters start: at the first one, unless you come from another on the path.
    private let chapter: String?

    init(section: Section, chapter: String? = nil) {
        _section = State(initialValue: section)
        self.chapter = chapter
    }

    var body: some View {
        let rows = GrammarRow.all(content.chapters, progress: store.progress)
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Show", selection: $section) {
                    ForEach(Section.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                ScrollViewReader { proxy in
                    ScrollView {
                        Group {
                            switch section {
                            case .weakest: weakest(rows)
                            case .topics: topics(rows)
                            case .chapters:
                                GrammarChapters(chapters: content.chapters, rows: rows)
                                    .onAppear { scroll(proxy) }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .padding(.bottom, 20)
                    }
                    .id(section)
                }
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Grammar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) {}
        }
    }

    private func scroll(_ proxy: ScrollViewProxy) {
        guard let chapter else { return }
        proxy.scrollTo(chapter, anchor: .top)
        // Once more when the chapters on the way there have their real heights.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { proxy.scrollTo(chapter, anchor: .top) }
    }

    @ViewBuilder private func weakest(_ rows: [GrammarRow]) -> some View {
        if rows.isEmpty {
            Text("Grammar you've learned shows up here, with how well you remember it.")
                .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                .card()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("Tap a rule to practise it.").font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                GrammarStrengthList(rows: rows, practise: practise)
            }
        }
    }

    private func topics(_ rows: [GrammarRow]) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach(content.grammar.groups) { group in
                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: group.title)
                    VStack(spacing: 0) {
                        ForEach(Array(group.topics.enumerated()), id: \.element.id) { index, topic in
                            NavigationLink {
                                GrammarTopicView(topic: topic, rows: rows.filter { topic.points.contains($0.id) }, practise: practise)
                            } label: {
                                GrammarTopicRow(topic: topic)
                            }
                            .buttonStyle(.plain)
                            if index < group.topics.count - 1 { Divider().overlay(Theme.line) }
                        }
                    }
                    .card(padding: 2)
                }
            }
        }
    }

    /// Closes the page and starts practice on one rule.
    private func practise(_ point: GrammarPoint) {
        guard let plan = LessonPlan.point(point, chapters: content.chapters, progress: store.progress, vocabulary: content.vocabulary) else {
            notice = "No practice items for this point yet."
            return
        }
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { router.lesson = plan }
    }
}

/// Every chapter with its rules, how well you know them, and its summary. A tap opens the cards.
private struct GrammarChapters: View {
    let chapters: [Chapter]
    let rows: [GrammarRow]
    @State private var point: GrammarPoint?
    @State private var pointChapter: Chapter?
    @State private var tipChapter: Chapter?

    var body: some View {
        let known = Dictionary(uniqueKeysWithValues: rows.map { ($0.id, $0) })
        LazyVStack(alignment: .leading, spacing: 22) {
            ForEach(chapters) { chapter in
                VStack(alignment: .leading, spacing: 10) {
                    title(chapter)
                    VStack(spacing: 0) {
                        ForEach(Array(chapter.grammarPoints.enumerated()), id: \.element.id) { index, grammar in
                            Button {
                                pointChapter = chapter
                                point = grammar
                            } label: {
                                rule(grammar, row: known[grammar.id])
                            }
                            .buttonStyle(.plain)
                            if index < chapter.grammarPoints.count - 1 { Divider().overlay(Theme.line) }
                        }
                    }
                    .card(padding: 2)
                    if chapter.tip != nil {
                        Button("Chapter summary") { tipChapter = chapter }
                            .buttonStyle(OutlineButtonStyle(text: Theme.unitText(chapter.unit)))
                    }
                }
            }
        }
        .sheet(item: $point) { grammar in
            TeachView(point: grammar, sentence: { id in pointChapter?.sentence(id) }, isReview: true) { point = nil }
        }
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
    }

    private func title(_ chapter: Chapter) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("EC \(chapter.number) · \(Journey.stop(chapter: chapter.number).town)")
                .capsLabel(.white.opacity(0.85), size: 13)
            Text(chapter.title).font(Theme.heading(21, relativeTo: .title3)).foregroundStyle(.white)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.unitFill(chapter.unit)))
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.unitEdge(chapter.unit)).offset(y: 4))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func rule(_ grammar: GrammarPoint, row: GrammarRow?) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(grammar.title).font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                if let rule = grammar.rule {
                    Text(rule).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                }
                if let row { Text(row.label).capsLabel(row.textColor, size: 13) }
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

// MARK: - How well a rule sticks

struct GrammarRow: Identifiable {
    var id: String { point.id }
    let point: GrammarPoint
    let chapter: Chapter
    let strength: Double?

    /// The rules you've learned, weakest first.
    static func all(_ chapters: [Chapter], progress: CourseProgress) -> [GrammarRow] {
        chapters.flatMap { chapter in
            chapter.grammarPoints.filter { progress.introducedPoints.contains($0.id) }.map {
                GrammarRow(point: $0, chapter: chapter, strength: progress.strength(of: $0.id, now: .now))
            }
        }
        .sorted { ($0.strength ?? 0) < ($1.strength ?? 0) }
    }

    /// Practised once, and mostly forgotten by now.
    var isRusty: Bool { strength.map { $0 < 0.6 } ?? false }

    var label: String {
        guard let strength else { return "Not practised" }
        if strength >= 0.85 { return "Fresh" }
        if strength >= 0.6 { return "Fading" }
        return "Rusty"
    }

    var color: Color {
        guard let strength else { return Theme.blue }
        if strength >= 0.85 { return Theme.green }
        if strength >= 0.6 { return Theme.gold }
        return Theme.red
    }

    var textColor: Color {
        guard let strength else { return Theme.blueText }
        if strength >= 0.85 { return Theme.greenText }
        if strength >= 0.6 { return Theme.goldText }
        return Theme.redText
    }
}

struct GrammarStrengthRow: View {
    let row: GrammarRow

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(row.point.title).font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Spacer(minLength: 8)
                    Text(row.label).capsLabel(row.textColor, size: 13)
                }
                QuestBar(value: row.strength ?? 0.04, color: row.color, height: 12)
                Text("\(Journey.stop(chapter: row.chapter.number).town) · EC \(row.chapter.number)")
                    .font(Theme.font(14, .semibold, relativeTo: .caption)).foregroundStyle(Theme.inkSoft)
            }
            Image(systemName: "chevron.right").font(.system(size: 15, weight: .heavy)).foregroundStyle(Theme.muted)
        }
        .padding(14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(row.point.title), \(row.label)")
        .accessibilityHint("Practise this grammar point")
        .accessibilityAddTraits(.isButton)
    }
}

/// Rules with their strength; a tap practises one.
struct GrammarStrengthList: View {
    let rows: [GrammarRow]
    let practise: (GrammarPoint) -> Void

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                Button { practise(row.point) } label: { GrammarStrengthRow(row: row) }
                    .buttonStyle(.plain)
                if index < rows.count - 1 { Divider().overlay(Theme.line) }
            }
        }
        .card(padding: 2)
    }
}

// MARK: - Topics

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
    /// The topic's rules you've learned, to practise from here. Not when the page is opened from a lesson.
    var rows: [GrammarRow] = []
    var practise: (GrammarPoint) -> Void = { _ in }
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
                if !rows.isEmpty {
                    SectionTitle(text: "Practise", trailing: "Weakest first")
                    GrammarStrengthList(rows: rows, practise: practise)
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
