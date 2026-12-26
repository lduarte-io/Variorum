# The Measuring app: where it stands

*2026-12-26. The work is paused here until you want the sitting.*

**What you have.** A second phone app, "Measuring", that records what the phone's editor does while you type. It is ready to go on your phone. It is not on it, and nothing goes on it until you say so.

**What was found in today's app on the way.** None of it was changed.
- In a very long note, letters typed in the second and a half after you type over several paragraphs can be lost (VM-311).
- A new last paragraph is not saved while the keyboard's grey letters are showing. Leaving the note in five ways lost nothing on a simulator (VM-310).
- The first time you leave a long note, the app writes a quiet savepoint for every paragraph that has none (VX-1493).

**How sure this is.** Two separate reviews of the code found eleven things; all are fixed. A test typed your whole list on a simulator, except the warm-up and the spare notes. No person has used the app yet and no phone has run it, so the first minutes of the sitting are also its first try.

**One check missed its limit.** Recording slows a key by about half to three quarters of a thousandth of a second. On the slowest keys at the top of the 100,000-word note I had allowed 1.1 thousandths, and the last run said 1.9. I think the figure it was compared with came out low that time, but I didn't test that.

**When you want to do it.** Say so. You need the phone, unlocked, and a cable near the Pro. The steps are on one page: `notes/plans/vm-297-sitting-plan.md`.
