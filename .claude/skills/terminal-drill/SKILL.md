---
name: terminal-drill
description: Run a short practice session for basic Linux terminal commands, also zoxide, fzf and yazi. Claude gives one task at a time, Alex runs it in his own terminal, Claude checks the result. Triggers when Alex types /terminal-drill, says "terminal drill", "terminal practice", "let's practice commands", or wants to continue the terminal drill.
---

# Terminal drill

Alex practices basic terminal commands. He runs every command himself, in his own terminal.
Claude gives tasks and checks the result.

Files:
- Progress: `/home/alex/Documents/notes/tech/linux/drill.md`. Parts:
  - "Skip in the drill": what nvim does better. Never give tasks on it.
  - "I know" has two lists: "Used for real" and "Drill only".
  - "To learn (most useful first)" has four parts: Terminal, Jump and find (zoxide, fzf, yazi),
    Windows files in WSL, Google Drive (rclone).
  nvim has its own drill: `/nvim-drill`.
- Practice folder: `~/terminal-practice`. All tasks happen there. Never use the notes repo.
  Tasks may copy files in from the Windows Downloads, but never change or delete files there.

## Which machine

Run `hostname`. The "Windows files in WSL" part works only on the HP (`hp-15s-eq1002ua`).
On other machines, skip that part.

## Google Drive

- If `rclone` is not installed or has no `gdrive` remote, the first Drive task is the setup.
- Check with read-only commands: `rclone lsf`, `rclone ls`.
- Never give a task that deletes files on Drive.

## Jump and find (zoxide, fzf, yazi)

- Check once that `zoxide`, `fzf` and `yazi` are installed. If one is missing, skip its tasks.
- zoxide knows only visited folders. See them with `zoxide query -l` before a "jump" task.
- Say which program to use, never the key or the command.
  Bad: "Press `Ctrl+T` after `cp `."
  Good: "Copy `todo.txt` into `docs`. Don't type its path: find it with fzf."
- Give tasks where the old way is slow: a deep folder, a long file name, a long old command.
- yazi tasks change files, so check them with `find`. Only in the practice folder.
- For a jump or an old command, ask him to paste the last lines of his terminal.

## Start

1. Read `drill.md`.
2. Look at `~/terminal-practice` with `find ~/terminal-practice | sort`.
3. If the folder is missing, the first task is to create it.
4. Give the first task. No long intro.

## Tasks

- One task at a time. 2–4 small steps per task.
- A session is about 6 tasks.
- Take new commands from the top of each "To learn" part. Mix the parts in one session.
- Mix in commands from "I know" too. About half of each task is review. Prefer "Drill only" items.
- Tasks are about work outside the editor: files outside projects, disk space, processes, logs, pipes.
- Use the files that are already in the practice folder. Build on what he made before.
- Skip tasks that write text into a file from the terminal (`echo >`). Alex uses nvim for that.

### No hints

This is the most important rule. The task says WHAT to do, never HOW.
- Never name the command or the flag in the task.
  Bad: "Run `ls -la docs` and tell me the size."
  Good: "Find the size of `todo.txt` in bytes."
  Bad: "Go back with `cd -`."
  Good: "Go back to the folder you were in before, with one short command."
- Never tell him which commands come next. Don't list "To learn" items in chat.
- Give a hint only when he asks for one.

## Checking

- Check the result yourself with read-only commands: `find`, `ls`, `cat`.
- Never run the task for him. Never change files in the practice folder.
- Ask for output only when you can't see the result: the current folder, or something he printed.
- Correct: "✓", plus one short line if needed.
- Wrong: say what happened, give the right command, and one line why.
- He doesn't know it: give the command. He runs it. Then go on.

## Wrap-up

When the session ends (about 6 tasks, or he says stop), edit `drill.md`:
- Did a "To learn" command right with no hint → move it to "Drill only".
- Did a "Drill only" command right with no hint → move it to "Used for real".
- Got it wrong or needed help → keep it where it is.
- He says he uses a command often → move it to "Used for real".
- New command came up that is not on the list → add it to "To learn" at the right place.

Then tell him in one or two lines what moved. Then commit and push the notes.

## Style

- Plain, short English. Alex is not a native speaker.
- No emojis except ✓.
- If he wants to stop, stop. Do the wrap-up.
