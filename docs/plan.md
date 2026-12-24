# Plan: rules that last, and more talking

Branch `improve/lasting-rules`, December 2026. It follows the analysis of 24 December. In short: Fleka explains grammar well, but the path lets rules fade and hardly ever has you say something of your own.

## Decided by simulation

A simulated learner starts at EC 10, does two steps a day and forgets at the usual rate. The slower learner keeps half of what each repetition adds. "Shaky" means a chance under 80% to recall the rule at the end of EC 30, out of 109 rules.

| | Days | Reviews | Still known | Shaky rules | Slower learner |
| --- | --- | --- | --- | --- | --- |
| Path today | 90 | 0 | 89% | 19 | 82%, 34 shaky |
| Review first when 4 rules are due, 4 rules a review | 118 | 55 | 93% | 5 | 88%, 16 shaky |
| **Review first when 8 rules are due, 8 rules a review** | 104 | 27 | 93% | 3 | 89%, 13 shaky |

Two decisions follow:

- The review becomes the next step on the path, and each one covers eight rules instead of four. That's one review about every fourth day.
- **Dropped: the stricter "easy" rating**, my first proposal in the analysis. On its own it changes nothing. With reviews on the path it nearly doubles them for two points more.

## What gets built

| # | Change | Where | Done when |
| --- | --- | --- | --- |
| 1 | A review is the next step once eight rules are due or one has waited a week, once a day at most. The lesson below it stays open. | `Lessons.swift`, `CourseProgress.swift`, `JourneyView.swift` | Simulation: under 5 shaky rules |
| 2 | Opening the rule during a question counts as help: the rule comes back sooner. | `LessonModel.swift`, `CourseProgress.swift` | Core test |
| 3 | A log of every rule you meet again, and one figure on the Me tab: how many you still knew after a week or more. | `CourseProgress.swift`, `ProfileView.swift` | Core test |
| 4 | Croatian fixes: finished actions (*pojeo*, *ispekla*, *otišao*), "It's cold" in EC 8, right answers that were refused, the hint about second place. | `tools/content`, `AnswerChecker.swift` | Of the 83 variants from the analysis, 78 are accepted, as a test. The other five say *pojeo* or *ispekla* for an unfinished action, so there the English changed |
| 5 | Every lesson ends with one of its sentences said aloud. | `Lessons.swift` | Curriculum test |
| 6 | A last step in every chapter, "Your turn": say or write something of your own, Gemini corrects it, and Grandma asks back. | `Lessons.swift`, `Grading.swift`, `YourTurnView.swift` | Core tests, app builds |
| 7 | Longer sentences with *ali*, *ili* and *jer* from EC 10 on, two in every practice round. | `tools/content`, `AnswerChecker.swift`, `Lessons.swift` | Every chapter from EC 10 has three or more |
| 8 | The stress on word cards, where it isn't on the first syllable. | `tools/content`, `LessonParts.swift` | Checked against Easy Croatian |
| 9 | A backup after every lesson, in a folder you pick once. | `App/Services`, `SettingsView.swift` | App builds |
| 10 | XP for rules you still knew instead of for flawless lessons, and a quests page only when a quest is done. | `LessonModel.swift`, `LessonView.swift` | Core test |

Not now: new chapters, because 181 steps are waiting from EC 10 on, and other learners.

## Rules for the work

- Saved progress counts finished steps, so new steps only go at the end of a chapter. Nothing you've done moves.
- Grammar points keep their ids and order.
- `main` stays as it is: a push there publishes a release and the course.
- No screenshot runs. The iOS build runs on the branch only to see that the app compiles.

## Expert rounds

After the build, six experts go over the result three times: a learning scientist, a psychologist, a linguist, a Croatian teacher, a developer and a learner. Each round looks at real lessons, the diff and the simulation, and ends in changes. Their notes go below.

### Round 1: what the learner has to say

- **Learner:** "In EC 2 Grandma asks me *Što kuhaš?*, and I can't name a dish as an object before EC 3. Later I understand her question and still don't know how to begin."
- **Teacher:** "She also forgets. Every answer goes to Gemini on its own, so she may ask where I live twice. And nobody tells her which words the learner knows."
- **Developer:** "All of that sits in the app, where nothing tests it."
- **Linguist:** "*jer* turns up in practice without a card. It's the one joiner with a rule of its own: it takes the first place, so *sam* follows at once. German speakers will put the verb last."
- **Learning scientist:** "Tap *I'm* in *I'm eating because I'm hungry* and you get *sam* on the first *I'm*. The help is wrong just where sentences get longer."
- **Psychologist:** "Asking *why* gives people a reason to use *jer*. *Say two things about yourself* doesn't."

Changed:

- Grandma gets the chat so far and the words you've met, answers your questions, and offers the first words of an answer if you ask for them. One answer up to EC 4, a chat of three from EC 5.
- What Gemini is asked and how its answer is read moved to `Grading.swift`, with tests.
- *jer* has its own part in the last lesson of EC 13, with three sentences.
- Five writing tasks ask for a reason or a *but*.
- Behind English words, joined sentences are linked one half at a time. That put 27 sentences right.

Left alone: "still knew" also counts a lucky pick among three. In a review most first questions have you build or write, so the figure is off by a point or so.

### Round 2: the first practice round, and what a reinstall does

- **Learning scientist:** "I counted. In the lessons you build, write or say 67% of the answers, in *Practice: mix it up* only 42%. After five lessons on a chapter, that's a step back."
- **Learning scientist, again:** "And why does a review ask for *čitam* when I write that ending every day?" The simulation says it hardly does: 7% of the places in reviews go to rules you've written five times or more in the ten days before. Not worth a mechanism of its own.
- **Developer:** "Reinstall Fleka in the evening, pick the same backup folder, and the first copy overwrites this morning's file with an empty one. The backup would destroy just what it's for. And if a copy fails, only Settings knows."
- **Learner:** "After a reinstall I see the welcome screens. How do I get my progress back from there?"
- **Psychologist:** "Gemini can say *wrong* and list no error. *Almost there* with nothing below it is the worst answer of all."
- **Teacher:** "I want to hear my sentence once it's put right. The 68 joined sentences are fine; one wrong option had an aunt called *he*."
- **Linguist:** "*profesOrica* and *televIzija* looked doubtful to me, but that's how Easy Croatian's book underlines them, so the cards agree with the course."

Changed:

- In the first practice round, 64% of the answers are now built or written, and every rule of the chapter comes up.
- A copy with more lessons in it than this iPhone is never overwritten or deleted. Pick a folder with such a copy, and Fleka offers to bring it back. The welcome screen has "I have a backup", and the Me tab says so when a copy fails.
- The verdict always fits the list of errors, and a tap reads the corrected answer aloud.
