import Foundation

/// The grammar book: full tables and rules to look things up, apart from the lessons. Written by tools/content/grammar.py.
public struct GrammarBook: Codable, Sendable, Equatable {
    public struct Group: Codable, Sendable, Equatable, Identifiable {
        public let title: String
        public let topics: [Topic]
        public var id: String { title }
    }

    public struct Topic: Codable, Sendable, Equatable, Identifiable {
        public let id: String
        public let title: String
        public let subtitle: String
        public let intro: [String]
        /// How it compares with Latin.
        public let latin: String?
        public let tables: [Table]
        public let rules: [Rule]
        /// The grammar points this topic belongs to.
        public let points: [String]
    }

    public struct Table: Codable, Sendable, Equatable {
        public let title: String?
        public let note: String?
        public let head: [String]
        public let rows: [[Cell]]
        /// A table of forms, which you can cover to test yourself.
        public let drill: Bool

        /// Chapters that bring forms you haven't had yet, in order.
        public func later(than chapter: Int) -> [Int] {
            Set(rows.joined().compactMap(\.ec).filter { $0 > chapter }).sorted()
        }
    }

    public struct Cell: Codable, Sendable, Equatable {
        /// Markdown: the ending is bold.
        public let t: String
        /// The chapter that teaches it; nil from the start.
        public let ec: Int?

        public func isKnown(at chapter: Int) -> Bool { (ec ?? 0) <= chapter }

        /// A form to say aloud, or nil for an ending like -om. Of two forms, the first.
        public var spoken: String? {
            let plain = t.replacingOccurrences(of: "*", with: "")
            guard let first = plain.split(whereSeparator: { "/,".contains($0) }).first?.trimmingCharacters(in: .whitespaces),
                  let letter = first.first, letter.isLetter else { return nil }
            return first
        }
    }

    public struct Rule: Codable, Sendable, Equatable {
        public struct Example: Codable, Sendable, Equatable {
            public let hr: String
            public let en: String
        }

        public let text: String
        public let examples: [Example]
        public let ec: Int?

        public func isKnown(at chapter: Int) -> Bool { (ec ?? 0) <= chapter }
    }

    /// Stands for "after the chapters we know of", as in grammar.py.
    static let later = 100

    public let groups: [Group]

    public init(groups: [Group] = []) { self.groups = groups }

    public var topics: [Topic] { groups.flatMap(\.topics) }

    /// Topics that go with a grammar point, or with a whole chapter ("ec15").
    public func topics(for id: String) -> [Topic] {
        topics.filter { $0.points.contains { $0 == id || $0.hasPrefix(id + ".") } }
    }

    /// "EC 35, 36 and later" for the chapters still to come.
    public static func names(of chapters: [Int]) -> String {
        let numbers = chapters.filter { $0 < later }.map(String.init)
        guard !numbers.isEmpty else { return "a later chapter" }
        if chapters.contains(where: { $0 >= later }) { return "EC " + numbers.joined(separator: ", ") + " and later" }
        guard numbers.count > 1, let last = numbers.last else { return "EC " + numbers[0] }
        return "EC " + numbers.dropLast().joined(separator: ", ") + " and " + last
    }
}
