# Fleka

A personal, Duolingo-style iPhone course for Croatian that follows [Easy Croatian](https://www.easy-croatian.com/) chapter by chapter. Vocabulary lives in Anki; Fleka drills grammar and sentence building, explains every mistake, and schedules grammar points with FSRS.

## How it is built

- **App:** SwiftUI, iOS 17+. `project.yml` is an [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec; the Xcode project is generated, not committed.
- **Widgets:** `Widgets/` draws the streak widgets (small and medium), a word of the day (small and medium) and a quiz you answer on the Home Screen (medium). The app hands them a snapshot and a deck of words and questions from what you've covered through the app group `group.com.mopamo.fleka` (`Shared/WidgetShare.swift`); `StreakWidget` and `WidgetDeck` in FlekaCore decide what they show.
- **Core logic:** `Core/` is a Swift package (answer checking, diacritics, form diagnosis, speech scoring, FSRS-6). Its tests run on Linux in CI.
- **Content:** `content/chapters/*.json`, one file per EC chapter (1 to 35 so far). `content/ec-index.json` lists all EC chapters.
- **Audio:** the iOS Croatian voice, offline, at the best quality installed on the phone. A trial in Settings swaps it for Supertonic 3, a speech model that runs on the phone after a download of 138 MB (`SupertonicVoice.swift`, `SupertonicEngine.swift`); `CastVoice.swift` in FlekaCore gives every character a voice. Whichever reads, `Loudness.swift` makes it as loud as a podcast (about −16 LUFS), and `SoundFX.swift` keeps the sound effects 10 dB or so below that. For this, the iOS voice first goes into a file (`PhoneVoice.swift`). `tools/tts/generate_audio.py` can still record sentences with ElevenLabs (`content/audio/config.json`, off), should recordings ever come back.
- **Art:** `python3 -I tools/art/draw_fleka.py App/Resources/Assets.xcassets` draws Fleka, the cast, the icons and the app icons you choose from in Settings (and, with `--widgets Widgets/Assets.xcassets`, the widget poses), one image per frame (`CAST_FRAMES`, `FLEKA_FRAMES`). `python3 -I tools/art/draw_scenes.py content/pictures` draws two pictures per story, transparent and without rooms: how it starts, which must not answer the story's questions, and how it ended, which shows after the last one. They are on trial: a switch in Settings, off at first. `Cast.swift` in FlekaCore says when each frame shows, and who says which sentence: someone it suits.
- **Grading model:** `tools/bakeoff/` compares Gemini models on 40 Croatian learner sentences.

## How a chapter teaches

Each chapter is written in `tools/content/chNN.py`; `python3 tools/content/build.py` turns it into the JSON the app ships.

- A grammar point comes in bites: a card or two with a question, then practice on just that, then the next bite.
- A card gives the rule first, then examples, then the question. Below that, "In detail" says everything else worth knowing: reasons, exceptions, typical slips, how people really say it, and what differs in Serbia (`more` and `M` in `tools/content/fleka.py`). It should never explain less than Easy Croatian does. Cases go by their names in Easy Croatian (nominative, accusative, DL, genitive), and each new case gets one card with all its endings.
- A lesson gets harder as it goes: after each card you understand, pick, then put together or type one word; then the words once more in pairs; then whole sentences from all the bites, heard first, then translated; then two you haven't had, one on this rule and one on an older one; then one said aloud (`LessonPlanner.lesson`, `Exercise.rank`). Only a new card starts easy again. Practice rounds and reviews are in the same order.
- After a mistake, an item like it comes next: the same rule, just as hard, another sentence. The missed one returns before the lesson moves on to whole sentences, or at the end if it was one (`Comeback.swift`). At most four such extras a lesson. Getting the extra right doesn't count as knowing the rule, since you've just read it; getting it wrong does count.
- A lesson brings six new words at most, and you only ever write words you've met.
- After you've picked a new form, you type it: the sentence has a gap and names the word to start from (*brat* → *bratu*). A wrong ending is a mistake, never a typo; only slips in the rest of the word are forgiven.
- "Is there a mistake?" wants the wrong word corrected, and about one sentence in four has nothing wrong with it.
- The app makes two kinds of item itself (`Chapter.withSpokenItems`): a meaning to catch by ear alone, and a sentence to say with only the English on screen. Every lesson ends with one of its sentences said aloud; more speaking comes in the second practice round and in reviews.
 Then it's your turn: you say or write something of your own, Gemini checks it, and Grandma asks back. Practice → Write opens the same chat for any task. The next chapter opens without these two.
- Under a wrong answer, "Explain my mistake" asks Gemini what's wrong with it (`Explaining.swift`); the rule and the examples below come from the course. Wrong explanations can be reported, Fleka's as well as Gemini's: they go to Settings → Flagged items (`Flags.swift`).
- Rules that are due come first on the path: once eight are, or one has waited for a week, a review of eight rules is the next step, once a day at most (`CourseProgress.reviewIsNext`). Opening a rule's card before you answer counts as help. `CourseProgress.recalls` logs whether you still knew each rule you met again.
- "What does this mean?" is for sentences with a new word. Once you know every word, it's the other way round: the English, and Croatian sentences to pick from (`pickSentence`, `Picker.fits`). The wrong ones have a wrong form, another word, or both (`wrong_sentences` in `tools/content/fleka.py`); swaps a Croatian might accept are listed in `NOT_WRONG`.
- The wrong answers to "What does this mean?" are close to the right one. Where two words can change, there are four answers (one, the other, both), so you need both. Otherwise two change the same place. A word you can read off the Croatian (*Ana*, *Zagreb*, *pizza*) is never swapped out. Where the builder has nothing close, they are written in `tools/content/meanings.py`.
- Longer sentences are two shorter ones joined by *ali*, *a*, *jer* or *ili* (`J` in `tools/content/fleka.py`), and every way to say the parts counts. From EC 10 on, a practice round has two at least.
- Word cards underline the stressed vowel where it isn't in the first syllable (`tools/content/stress.py`).
- From EC 5 on, every other chapter has a review step on the path: 14 items on the four chapters before it, the shakiest rules first.
- EC 12, 13 and 15 have a step of set phrases before the story (`tools/content/phrases.py`): ordering, saying who you are, asking the way. Eight phrases learned whole, on two cards, then picked, built, typed and said. Their grammar isn't asked for, nothing else draws on them, and the step can be left out.
- Every word can be tapped, in Croatian and in English. `tools/content/taps.py` works out which Croatian words stand behind each English one. Words you look up are kept in Practice → Words and can be exported for Anki.
- Words a picture shows clearly have one (`tools/content/pictures.py`). "Which of these is *pas*?" comes at most once a lesson, or the other way round for a word you already know. It counts for the word, not for the rule.
- A word can have a second meaning (`senses` in `tools/content/ch22.py`): a tap on *mi* says "we" in one sentence and "to me" in another.
- A chapter opens once the one before it is practised. Jumping ahead takes a test on everything in between, with a few hearts.
- `tools/check/cards.py` finds words that no card has explained, `tools/check/order.py` forms that come before their lesson, `tools/check/dictionary.py` checks every word and form against open Croatian dictionaries, and `CurriculumTests` walks through the whole course as a learner would.
- A review takes on up to eight due rules. Up to four of your mistakes from earlier days come with it, in place of second questions on the same rules (`LessonPlanner.review`).
- With nothing due, Strengthen mixes all weak spots into one session of 12: an item on each, the worst first, then more rounds. A spot that only needs another day waits until tomorrow (`LessonPlanner.weakSpots`).

## Games

Thirteen mini-games, each with three levels and a star per level (`MiniGames.swift` and `MoreGames.swift` in FlekaCore, `GameShell.swift` in the app):

- **Pairs:** match words to meanings against the clock, with new pairs coming in as others go.
- **By ear:** the same with the Croatian only spoken.
- **Beat the clock:** a few questions that all have to be right in time, the shakiest rules first. What you miss comes back, and the clock waits while you read the answer.
- **Speed round:** one tap per question, as many as you can in a minute.
- **On, ona, ono:** nouns by gender, from EC 10 on.
- **Text back:** a character messages you and you pick the reply. The chats are written by hand in `Chats.swift` and only use words you've met.
- **Mini crossword:** the clue is a sentence with a word left out, typed on a keyboard with č, ć, đ, š and ž.
- **Odd one out:** three words of one kind and one of another.
- **Fill the table:** a verb's persons or a noun's cases, put in place. A wrong tap costs three seconds.
- **Three lives:** quick questions until your third mistake.
- **Case buckets:** which case is this noun in? Only cases you've been taught, and only forms that can't be two.
- **Spell it:** tap a word together from nine letters, with look-alikes such as č and ć among them.
- **Bubbles:** build a word from drifting pieces, one of them a stray on level 3.

The characters by the path open them. Each has a favourite game (`Cast.favourite`), and wakes up once you reach the step they stand by. Their game starts with the words and rules of that chapter, and every character keeps stars of their own. Practice → Games has them all, with everything you've covered so far. Games only use words and rules you've met. They bring 10 XP at most and don't move the review schedule.

Two words that mean the same never share a board (*tvoj* and *vaš*, *grad* and *gradski*). A pair you mix up comes back a few pairs later.

## The grammar page

Practice → Grammar has three parts: the rules you've learned, weakest first; every table by topic; every card by chapter, or the whole chapter to read in one go. The path opens it at the chapters. The tables hold every declension, conjugation and rule on 20 pages. They're written in `tools/content/grammar.py` and come with the course, so new tables need no app update.

- A cell ending in `@35` comes in EC 35 and stays grey until you open that chapter.
- "Test me" covers a table: say the form, then tap to check.
- The book on a unit's banner opens it at the chapter you're looking at, the flag at the chapter you're in.
- Lesson cards and chapter tips link to the pages that list their grammar point (`points`).
- The case order is N, A, G, DL, I, V: masculine A looks like N for things and like G for men and animals.
- `python3 tools/check/tables.py` checks the noun forms against two dictionaries and the spelling of the rest.

## New chapters without an app update

The app ships with a course and looks for a newer one on the `course` branch. `content/pack.json` lists every chapter and picture with its SHA-256; `build.py` raises its version whenever something changes.

- To publish, merge to `main`. The course goes live once the tests pass, and the app fetches only the changed files.
- The grammar points of a published chapter must keep their ids and order, since progress is saved as a number of steps. The app refuses a pack that changes them; ship that with an app update. A new step goes at the end of a chapter, or `CourseProgress.upgrade` has to move saved steps under a new version, as for the phrase steps.
- If old apps can't read new content, raise `PACK_FORMAT` in `tools/content/fleka.py` and `ContentPack.supportedFormat` together.

## Releasing the app

Merging to `main` doesn't build the app. When there's something worth installing, move `build` up to `main`:

```
git fetch origin && git push origin origin/main:build
```

That builds once, releases and updates the AltStore feed on `main`. `build` only ever follows `main`: don't commit to it. Lessons don't wait for this, so after raising `PACK_FORMAT`, release right away: older apps get no new lessons until they're updated.

## Cyrillic

Practice → Cyrillic teaches the thirty Serbian letters in five groups (`Cyrillic.swift` in FlekaCore): meet them, pick the Latin letter, type course words back into Latin, build words from tiles. The words keep their Croatian spelling. It doesn't touch the path.

## CI

| Workflow | Runs | Result |
| --- | --- | --- |
| Core tests | pushes, except to `build` and docs-only ones | Swift tests on Linux, Python tools check; on `main`, publishes the course to the `course` branch |
| iOS build | pushes to `build`; by hand on any other branch to check that it compiles | unsigned `.ipa` as a GitHub release and AltStore feed update; simulator screenshots only when started by hand with a `shots` pattern |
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
