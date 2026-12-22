# Dictionary entries: parked on 22 Dec 2026

Unfinished, and only on the `dictionary` branch. Nothing in the app uses it yet.

## Idea
- Tapping a word shows the headword, its kind (noun, feminine) and the meaning, plus a "Full entry" button.
- The full entry lists every form, the verb's perfective partner, the cases it takes, example sentences and a Wiktionary link.
- A full entry gives the answer away, so it should open only after you've answered, in stories, in "What does this mean?" and from Practice → Words. Never in tests.

## What exists
- `tools/content/entries.py` builds an entry for each of the 411 course words: rules plus listed exceptions.
- `tools/content/build.py` writes them to `content/dictionary/entries.json` (about 100 KB).
- `tools/check/dictionary.py` has a new `entry_problems` that compares the forms with UniMorph (from Wiktionary) and Apertium.

## Findings
- UniMorph alone covers 114 of 142 nouns, 38 of 59 verbs and 30 of 66 adjectives. With Apertium, 33 of the 411 words had forms neither knows, mostly pronouns, possessives, place names and languages.
- The check caught real mistakes in the rules: trg and vrh have no written vowel, so they need trgovi and vrhovi (fixed).
- Both sources often list only the long adjective forms (slijepoga, slijepima); slijepog and slijepim are right too.
- The perfective partners, comparatives and case notes were written from memory. Partners are only checked for being perfective verbs; otpjevati, zijevnuti and poželjeti aren't in the data.
- UniMorph is CC BY-SA and Apertium is GPL: use them to check, don't copy their tables into the app.

## Still to do
1. Run the check, read the words it can't confirm, and list those in `reviewed.json` under `entries`. The check fails until then.
2. Add `content/dictionary` to `project.yml` and to the diff in `core.yml`.
3. Build the app side: load the entries, extend the tap bubble, add the entry screen, open it from Practice → Words.
4. Tests, credits, release.
