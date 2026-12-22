# Fleka

A personal, Duolingo-style iPhone course for Croatian that follows [Easy Croatian](https://www.easy-croatian.com/) chapter by chapter. Vocabulary lives in Anki; Fleka drills grammar and sentence building, explains every mistake, and schedules grammar points with FSRS.

## How it is built

- **App:** SwiftUI, iOS 17+. `project.yml` is an [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec; the Xcode project is generated, not committed.
- **Core logic:** `Core/` is a Swift package (answer checking, diacritics, form diagnosis, speech scoring, FSRS-6). Its tests run on Linux in CI.
- **Content:** `content/chapters/*.json`, one file per EC chapter (1 to 20 so far). `content/ec-index.json` lists all EC chapters.
- **Audio:** the iOS Croatian voice, offline, at the best quality installed on the phone. `tools/tts/generate_audio.py` can still record sentences with ElevenLabs (`content/audio/config.json`, off), should recordings ever come back.
- **Grading model:** `tools/bakeoff/` compares Gemini models on 40 Croatian learner sentences.

## How a chapter teaches

Each chapter is written in `tools/content/chNN.py`; `python3 tools/content/build.py` turns it into the JSON the app ships.

- A grammar point comes in bites: a card or two with a question, then practice on just that, then the next bite.
- A lesson brings six new words at most, and you only ever write words you've met.
- Every lesson warms up with two older items; practice rounds mix in three from earlier chapters. A short story closes the chapter.
- From EC 5 on, every other chapter has a review step on the path: 14 items on the four chapters before it, the shakiest rules first.
- Every word can be tapped, in Croatian and in English. `tools/content/taps.py` works out which Croatian words stand behind each English one. Words you look up are kept in Practice → Words and can be exported for Anki.
- A chapter opens once the one before it is practised. Jumping ahead takes a test on everything in between, with a few hearts.
- `tools/check/cards.py` finds words that no card has explained, `tools/check/dictionary.py` checks every word and form against open Croatian dictionaries, and `CurriculumTests` walks through the whole course as a learner would.

## CI

| Workflow | Runs | Result |
| --- | --- | --- |
| Core tests | every push | Swift tests on Linux, Python tools check |
| iOS build | pushes to `App/`, `Core/`, `content/` | unsigned `.ipa` as a GitHub release and AltStore feed update; simulator screenshots only when started by hand with a `shots` pattern |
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
