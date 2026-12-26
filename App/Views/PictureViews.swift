import SwiftUI
import FlekaCore

/// A word's picture. In dark mode it sits on a light plate, so black and dark blue ones stay visible.
struct PictureView: View {
    let name: String
    let size: CGFloat
    /// On a coloured plate: snow and the white circle would vanish on a white screen. In the dark, all pictures have a light one.
    var plate = false
    @EnvironmentObject private var content: ContentStore
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        if let image = content.picture(name) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .padding(plate || scheme == .dark ? size * 0.1 : 0)
                .frame(width: size, height: size)
                .background(RoundedRectangle(cornerRadius: size * 0.2, style: .continuous).fill(scheme == .dark ? Color(white: 0.94) : plate ? Theme.blueTint : .clear))
                .accessibilityHidden(true)
        }
    }
}

/// One word and its picture: "Which of these is pas?" with four pictures, or a picture with four words.
struct PictureExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State private var selected: String?

    private var target: Word? { model.vocabulary.pictured(in: exercise) }
    /// The picture is given, the word is the answer. By the ID: "hotel" is both a word and its picture's name.
    private var isNaming: Bool { exercise.id.hasSuffix(".name") }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if isNaming { naming } else { finding }
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, autoCheck: true, giveUp: {
                model.giveUp(solution: target?.name)
            }, check: check)
        }
        .onAppear { if !isNaming { play() } }
    }

    @ViewBuilder private var finding: some View {
        VStack(alignment: .leading, spacing: 10) {
            ExerciseTitle(title: "Which of these is")
            HStack(spacing: 10) {
                SpeakerGlyph(size: 28, action: play)
                Text("\(target?.name ?? exercise.prompt ?? "")?")
                    .font(Theme.heading(34, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.purpleText)
            }
        }
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14) {
            ForEach(exercise.options ?? [], id: \.self) { option in
                PictureTile(name: option, label: word(for: option)?.brief ?? option, look: look(option)) { answer(option) }
            }
        }
        .allowsHitTesting(!model.isShowingFeedback)
    }

    @ViewBuilder private var naming: some View {
        ExerciseTitle(title: "Which word fits the picture?")
        PictureView(name: exercise.prompt ?? "", size: 140, plate: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement()
            .accessibilityLabel(target?.brief ?? "")
        VStack(spacing: 12) {
            ForEach(exercise.options ?? [], id: \.self) { option in
                OptionButton(text: option, look: look(option)) { answer(option) }
            }
        }
        .allowsHitTesting(!model.isShowingFeedback)
    }

    /// The word an option stands for, whether it's a picture or the word itself.
    private func word(for option: String) -> Word? {
        content.allChapters.lazy.flatMap { $0.words ?? [] }.first { $0.clearPicture != nil && (isNaming ? $0.name : $0.pic) == option }
    }

    private func answer(_ option: String) {
        guard selected == nil, !model.isShowingFeedback else { return }
        withAnimation(.easeOut(duration: 0.1)) { selected = option }
        if isNaming { speaker.say(option) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { check() }
    }

    private func look(_ option: String) -> OptionButton.Look {
        if model.isShowingFeedback {
            if option == exercise.answer { return .correct }
            return option == selected ? .wrong : .idle
        }
        return option == selected ? .selected : .idle
    }

    private func check() {
        guard let selected else { return }
        var lines = exercise.explain.map { [$0] } ?? []
        let other = selected == exercise.answer ? nil : word(for: selected)
        if let other { lines.append("You picked **\(other.name)** = \(other.brief)") }
        model.submit(correct: selected == exercise.answer, lines: lines, picked: other?.name)
    }

    private func play() {
        if let word = target?.name { speaker.say(word) }
    }
}

/// One picture to tap, with the same borders as the text options.
struct PictureTile: View {
    let name: String
    let label: String
    let look: OptionButton.Look
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PictureView(name: name, size: 96, plate: true)
                .frame(maxWidth: .infinity, minHeight: 122)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(look.fill)
                    .shadow(color: look.border, radius: 0, x: 0, y: 2))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(look.border, lineWidth: 2))
                .padding(.bottom, 2)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
        .accessibilityHint("Answers right away")
        .accessibilityValue(look == .correct ? "correct" : look == .wrong ? "wrong" : "")
    }
}

/// "EC 21 is here": shown on the path when a new chapter has arrived.
struct NewsCard: View {
    let chapters: [Chapter]
    let close: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "sparkles").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.goldText)
            VStack(alignment: .leading, spacing: 2) {
                Text(chapters.count == 1 ? "EC \(chapters[0].number) is here" : "\(chapters.count) new chapters are here")
                    .font(Theme.font(17, .bold, relativeTo: .headline)).foregroundStyle(Theme.ink)
                Text(chapters.map { "\(Journey.stop(chapter: $0.number).town): \($0.title)" }.prefix(3).joined(separator: "\n"))
                    .font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
            Button(action: close) {
                Image(systemName: "xmark").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.muted).frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
        .card()
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}
