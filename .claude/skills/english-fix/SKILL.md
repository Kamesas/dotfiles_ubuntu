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
3. Say the pattern in one line, with one wrong → right example. Then give task 1.
4. Remind him once: speaking aloud (voice typing) is better than typing.

## Tasks (about 10 minutes)

16 tasks. Give a short Ukrainian sentence, he translates it into English. One task per message.

- 10 use the focus pattern, 6 use other patterns from the list. Mix them and don't say which
  is which.
- Always new sentences. Use everyday topics.
- Note the time with `date +%s` at the start and the end.

## Feedback

- Correct: `✓` and the next task.
- Mistake in a listed pattern: show the right sentence. He writes the whole sentence again.
  Ask a similar task 3 tasks later.
- Other mistakes: ignore.
- No rule explanations, unless he asks.

## End

1. Show the score (right on the first try) and the seconds per task.
2. Add one line under `## Sessions` in the progress file:
   `date · pattern · 14/16 40s`
3. Update the stage:
   - `new` → `practice` after the first session.
   - `practice` → `check` after 2 sessions on different days with no focus mistake.
     Then the next pattern becomes the focus.
   - `check`: this pattern still appears in the other tasks. After 2 weeks with no mistake → `done`.
     A mistake → back to `practice`.
4. `cd ~/Documents/notes && git add english/fix.md && git commit -qm "English: fix session" && git push -q`
