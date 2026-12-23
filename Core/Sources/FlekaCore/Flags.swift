import Foundation

/// Something you told Fleka is wrong with an item.
public struct ItemFlag: Codable, Sendable, Equatable, Identifiable {
    public enum Reason: String, Codable, Sendable, CaseIterable {
        case croatian, answer, english, other

        public var title: String {
            switch self {
            case .croatian: return "The Croatian is wrong or sounds odd"
            case .answer: return "My answer should be right"
            case .english: return "The English is wrong or confusing"
            case .other: return "Something else"
            }
        }
    }

    public var id: String { exercise }
    public let exercise: String
    public let sentence: String?
    public let kind: String
    public let reason: Reason
    public let note: String
    /// Your answer, and the item as it was when you flagged it.
    public let typed: String?
    public let hr: String
    public let en: String
    /// Everything about the item you could object to, so an update that changes any of it shows.
    public let content: String
    public let date: Date
    /// The app version, so a fix can be told from the original.
    public let version: String

    public init(exercise: Exercise, sentence: Sentence?, reason: Reason, note: String, typed: String?, date: Date, version: String) {
        self.exercise = exercise.id
        self.sentence = exercise.sentence
        kind = exercise.kind
        self.reason = reason
        self.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        self.typed = typed
        content = ItemFlag.content(of: exercise, sentence: sentence)
        hr = sentence?.hr ?? exercise.acceptedAnswers.first ?? exercise.prompt ?? ""
        en = sentence?.en ?? exercise.en ?? ""
        self.date = date
        self.version = version
    }

    /// A rejected answer only takes out its own item; a doubtful sentence goes with all its items.
    var hidesSentence: Bool { reason != .answer }

    static func content(of item: Exercise, sentence: Sentence?) -> String {
        [sentence?.hr, sentence?.en, item.prompt, item.en, item.answer, item.options?.joined(separator: " / "), item.explain]
            .map { $0 ?? "" }.joined(separator: "\n")
    }

    /// Fixed once an update changed the item, or accepts your answer. The item then comes back.
    /// `lexicon` is the whole course's: it judges the answer as a lesson does.
    public func isFixed(in chapters: [Chapter], lexicon: FormLexicon) -> Bool {
        for chapter in chapters {
            guard let item = chapter.exercises.first(where: { $0.id == exercise }) else { continue }
            if ItemFlag.content(of: item, sentence: chapter.sentence(sentence)) != content { return true }
            if reason == .answer, let typed {
                return AnswerChecker.check(typed, accepted: item.acceptedAnswers, lexicon: lexicon).accepted
            }
            return false
        }
        return true  // the item is gone
    }
}

extension Chapter {
    /// The chapter without the items these flags take out of practice.
    public func hiding(_ flags: [ItemFlag]) -> Chapter {
        let items = Set(flags.map(\.exercise))
        let doubtful = Set(flags.filter(\.hidesSentence).compactMap(\.sentence))
        guard exercises.contains(where: { items.contains($0.id) || $0.sentence.map(doubtful.contains) ?? false }) else { return self }
        return Chapter(id: id, number: number, title: title, unit: unit, unitName: unitName, ecUrl: ecUrl,
                       grammarPoints: grammarPoints, tip: tip, sentences: sentences,
                       exercises: exercises.filter { !items.contains($0.id) && !($0.sentence.map(doubtful.contains) ?? false) },
                       forms: forms, words: words, writing: writing, story: story)
    }
}

extension CourseProgress {
    /// Adds a flag, or replaces the one on the same item. Mistakes you made on it no longer count,
    /// neither for the mistakes review nor for your weak spots.
    public mutating func add(flag: ItemFlag) {
        flags.removeAll { $0.exercise == flag.exercise }
        flags.append(flag)
        mistakes = mistakes.filter { id, _ in
            id != flag.exercise && !(flag.hidesSentence && flag.sentence.map { id.hasPrefix($0 + ".") } ?? false)
        }
        let sentence = flag.sentence ?? flag.exercise
        errorLog.removeAll { $0.exercise == flag.exercise || (flag.hidesSentence && $0.sentence == sentence) }
        let mode = Exercise(id: flag.exercise, kind: flag.kind).mode
        for (key, var record) in spots {
            let before = record.outcomes.count
            record.outcomes.removeAll { $0.result != .right && $0.sentence == sentence && (flag.hidesSentence || $0.mode == mode) }
            guard record.outcomes.count < before else { continue }
            if !record.showsPattern {
                record.weakSince = nil
                record.errorModes = Set(record.misses.map(\.mode))
            }
            spots[key] = record
        }
    }

    public mutating func removeFlag(_ exercise: String) {
        flags.removeAll { $0.exercise == exercise }
    }

    /// The flags as text to send for checking.
    public static func report(_ flags: [ItemFlag]) -> String {
        let lines = flags.map { flag -> String in
            var line = "\(flag.exercise) (\(flag.version)): \(flag.reason.title)\n  \(flag.hr) = \(flag.en)"
            if let typed = flag.typed, !typed.isEmpty { line += "\n  My answer: \(typed)" }
            if !flag.note.isEmpty { line += "\n  Note: \(flag.note)" }
            return line
        }
        return "Fleka: \(flags.count) flagged item\(flags.count == 1 ? "" : "s")\n\n" + lines.joined(separator: "\n\n")
    }
}
