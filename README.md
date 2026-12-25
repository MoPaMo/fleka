# Fleka

A personal, Duolingo-style iPhone course for Croatian that follows [Easy Croatian](https://www.easy-croatian.com/) chapter by chapter. Vocabulary lives in Anki; Fleka drills grammar and sentence building, explains every mistake, and schedules grammar points with FSRS.

## How it is built

- **App:** SwiftUI, iOS 17+. `project.yml` is an [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec; the Xcode project is generated, not committed.
- **Widgets:** `Widgets/` draws the streak widgets (small and medium), a word of the day (small and medium) and a quiz you answer on the Home Screen (medium). The app hands them a snapshot and a deck of words and questions from what you've covered through the app group `group.com.mopamo.fleka` (`Shared/WidgetShare.swift`); `StreakWidget` and `WidgetDeck` in FlekaCore decide what they show.
- **Core logic:** `Core/` is a Swift package (answer checking, diacritics, form diagnosis, speech scoring, FSRS-6). Its tests run on Linux in CI.
- **Content:** `content/chapters/*.json`, one file per EC chapter (1 to 30 so far). `content/ec-index.json` lists all EC chapters.
- **Audio:** the iOS Croatian voice, offline, at the best quality installed on the phone. A trial in Settings swaps it for Supertonic 3, a speech model that runs on the phone after a download of 138 MB (`SupertonicVoice.swift`, `SupertonicEngine.swift`); `CastVoice.swift` in FlekaCore gives every character a voice. `tools/tts/generate_audio.py` can still record sentences with ElevenLabs (`content/audio/config.json`, off), should recordings ever come back.
- **Art:** `python3 -I tools/art/draw_fleka.py App/Resources/Assets.xcassets` draws Fleka, the cast, the icons and the app icons you choose from in Settings (and, with `--widgets Widgets/Assets.xcassets`, the widget poses), one image per frame (`CAST_FRAMES`, `FLEKA_FRAMES`). `python3 -I tools/art/draw_scenes.py content/pictures` draws two pictures per story, transparent and without rooms: how it starts, which must not answer the story's questions, and how it ended, which shows after the last one. They are on trial: a switch in Settings, off at first. `Cast.swift` in FlekaCore says when each frame shows, and who says which sentence: someone it suits.
- **Grading model:** `tools/bakeoff/` compares Gemini models on 40 Croatian learner sentences.

## How a chapter teaches

Each chapter is written in `tools/content/chNN.py`; `python3 tools/content/build.py` turns it into the JSON the app ships.

- A grammar point comes in bites: a card or two with a question, then practice on just that, then the next bite.
- A card gives the rule first, then examples, then the question. Cases go by their names in Easy Croatian (nominative, accusative, DL, genitive), and each new case gets one card with all its endings.
- A lesson brings six new words at most, and you only ever write words you've met.
- After you've picked a new form, you type it: the sentence has a gap and names the word to start from (*brat* → *bratu*). A wrong ending is a mistake, never a typo; only slips in the rest of the word are forgiven.
- "Is there a mistake?" wants the wrong word corrected, and about one sentence in four has nothing wrong with it.
- The app makes two kinds of item itself (`Chapter.withSpokenItems`): a meaning to catch by ear alone, and a sentence to say with only the English on screen. Speaking comes in the second practice round and in reviews.
- Every lesson warms up with two older items; practice rounds mix in three from earlier chapters. A short story closes the chapter: you answer questions, pick how a line ends, build one, tap a word, listen before you read, then fill gaps and put events in order (`tools/content/story_tasks.py`).
- From EC 5 on, every other chapter has a review step on the path: 14 items on the four chapters before it, the shakiest rules first.
- Every word can be tapped, in Croatian and in English. `tools/content/taps.py` works out which Croatian words stand behind each English one. Words you look up are kept in Practice → Words and can be exported for Anki.
- Words a picture shows clearly have one (`tools/content/pictures.py`). "Which of these is *pas*?" comes at most once a lesson, or the other way round for a word you already know. It counts for the word, not for the rule.
- A word can have a second meaning (`senses` in `tools/content/ch22.py`): a tap on *mi* says "we" in one sentence and "to me" in another.
- A chapter opens once the one before it is practised. Jumping ahead takes a test on everything in between, with a few hearts.
- `tools/check/cards.py` finds words that no card has explained, `tools/check/order.py` forms that come before their lesson, `tools/check/dictionary.py` checks every word and form against open Croatian dictionaries, and `CurriculumTests` walks through the whole course as a learner would.

## New chapters without an app update

The app ships with a course and looks for a newer one on the `course` branch. `content/pack.json` lists every chapter and picture with its SHA-256; `build.py` raises its version whenever something changes.

- To publish, merge to `main`. The course goes live once the tests pass, and the app fetches only the changed files.
- The grammar points of a published chapter must keep their ids and order, since progress is saved as steps. The app refuses a pack that changes them; ship that with an app update.
- If old apps can't read new content, raise `PACK_FORMAT` in `tools/content/fleka.py` and `ContentPack.supportedFormat` together.

## CI

| Workflow | Runs | Result |
| --- | --- | --- |
| Core tests | every push | Swift tests on Linux, Python tools check; on `main`, publishes the course to the `course` branch |
| iOS build | pushes to `App/`, `Core/` | unsigned `.ipa` as a GitHub release and AltStore feed update; simulator screenshots only when started by hand with a `shots` pattern |
| Grading bake-off | manual | report on the `ci-bakeoff` branch |
| Audio | manual (off) | recordings committed to `content/audio/` |

Repository secrets: `GEMINI_API_KEY`; `ELEVENLABS_API_KEY` only matters if the audio workflow comes back.

## Install with AltStore

Add this source in AltStore (Browse → Sources → +):

```
https://raw.githubusercontent.com/MoPaMo/fleka/main/altstore/source.json
```

## Credits

See [CREDITS.md](CREDITS.md).
