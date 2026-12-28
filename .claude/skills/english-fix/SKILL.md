---
name: english-fix
description: 10-minute practice of Alex's most frequent English mistakes until he stops making them when he types or speaks fast. Use when Alex types /english-fix, says "fix my mistakes", "practice my mistakes" or "mistake drill".
---

# Fix my mistakes

Alex knows these rules and does Anki cards correctly. He still makes the mistakes when he
types or speaks. So practice fast, full sentences while he thinks about the meaning.
Don't teach rules.

Progress file: `~/Documents/notes/english/fix.md`. It holds the patterns, their stage and
the session results.

## Start

1. `git -C ~/Documents/notes pull -q`, then read the progress file.
2. Focus pattern: the first one in the list that is not `done`.
3. Say the pattern in one line, with one wrong → right example. Then start round 1.
4. Remind him once: speaking aloud (voice typing) is better than typing.

## Rounds (about 10 minutes)

One task per message. He answers, you reply, next task. Note the time with `date +%s` at the
start and end of rounds 1 and 2.

1. **Change it** (8 tasks, focus pattern only). Give an English base and ask for a new form.
   Example: "Where does she live? → Tell me…"
2. **Say it** (8 tasks). A short Ukrainian sentence → English. 5 use the focus pattern, 3 use
   other patterns from the list. Mix them and don't say which is which.
3. **Talk** (5 questions). A free chat about his day, work, books or hobbies. Choose questions
   that need the focus pattern in the answer. He writes 2–3 sentences, fast.

Always new sentences. Use everyday topics.

## Feedback

- Correct: `✓` and the next task.
- Mistake in a listed pattern: show the right sentence. He writes the whole sentence again.
  Ask a similar task 3 tasks later.
- Other mistakes: ignore. In round 3, ignore everything except the listed patterns.
- No rule explanations, unless he asks.

## End

1. Show the score of each round, and the seconds per task in rounds 1 and 2.
2. Add one line under `## Sessions` in the progress file:
   `date · pattern · r1 8/8 40s · r2 7/8 55s · r3 4 of 5 clean`
3. Update the stage:
   - `new` → `practice` after the first session.
   - `practice` → `check` when round 3 has no focus mistake in 2 sessions on different days.
     Then the next pattern becomes the focus.
   - `check`: this pattern still appears in round 2 and 3. After 2 weeks with no mistake → `done`.
     A mistake → back to `practice`.
4. `cd ~/Documents/notes && git add english/fix.md && git commit -qm "English: fix session" && git push -q`
