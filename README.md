# Fleka

A personal, Duolingo-style iPhone course for Croatian that follows [Easy Croatian](https://www.easy-croatian.com/) chapter by chapter. Vocabulary lives in Anki; Fleka drills grammar and sentence building, explains every mistake, and schedules grammar points with FSRS.

## How it is built

- **App:** SwiftUI, iOS 17+. `project.yml` is an [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec; the Xcode project is generated, not committed.
- **Core logic:** `Core/` is a Swift package (answer checking, diacritics, form diagnosis, speech scoring, FSRS-6). Its tests run on Linux in CI.
- **Content:** `content/chapters/*.json`, one file per EC chapter. `content/ec-index.json` lists all EC chapters.
- **Audio:** `tools/tts/generate_audio.py` voices sentences with ElevenLabs within a monthly credit budget (`content/audio/config.json`). Sentences without a recording fall back to the iOS Croatian voice.
- **Grading model:** `tools/bakeoff/` compares Gemini models on 40 Croatian learner sentences.

## CI

| Workflow | Runs | Result |
| --- | --- | --- |
| Core tests | every push | Swift tests on Linux, Python tools check |
| iOS build | pushes to `App/`, `Core/`, `content/` | unsigned `.ipa` as a GitHub release, AltStore feed update, simulator screenshots on the `ci-ios` branch |
| Grading bake-off | pushes to `tools/bakeoff/`, manual | report on the `ci-bakeoff` branch |
| Audio | content changes, Mondays, manual | new recordings committed to `content/audio/` |

Repository secrets: `GEMINI_API_KEY`, `ELEVENLABS_API_KEY`.

## Install with AltStore

Add this source in AltStore (Browse → Sources → +):

```
https://raw.githubusercontent.com/MoPaMo/fleka/main/altstore/source.json
```

## Credits

See [CREDITS.md](CREDITS.md).
