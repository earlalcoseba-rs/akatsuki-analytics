---
name: aa-save-changes
description: Save the progress of a Power BI project to its handoff guide, HANDOFF.md, right now. Use when the user types /aa-save-changes, or asks to save progress or update the handoff. Not for committing to Git, publishing a report or saving the report file itself.
---

# Save progress now

Bring HANDOFF.md fully up to date at once, whatever step the work is in, so that someone else could continue from the project folder alone. Save first. Do not finish the current step, start another one or hold an interview.

1. **Find the guide.** Use the HANDOFF.md in the project folder you are working in. If there is none, create it there from `../kuchiyose-no-jutsu/templates/handoff.md`. If you cannot tell which folder is meant, ask that one question.
2. **Check who has it.** If **Working now** names someone other than the user, write nothing. Say who has it and when it was last updated. If this chat read or saved the guide before, and **Working now** or **Updated** is not what it last saw, also write nothing. Say that someone else has worked on it since, and offer to read the guide and the files again first.
3. **Update every section** from this chat and the files. Add requests and decisions that are missing, above all changes that were made only in chat. Correct the spelling in the user's words and take private details out of them, and change nothing else. For a step that is not finished, write under **In progress** what is done, what is not, which files it touched and whether they are safe to use. Compare your claims with the files. Use Checked only for a check that ran. Set **Next** to one clear action and **Updated** to the current time.
4. **Keep private details out.** No names of customers, patients or other private people, no data rows, no account numbers, no passwords, keys or connection strings. This applies to quoted requests too: write [removed] in the gap. Use roles for people who are not on the project.
5. **Read the saved file back**, then confirm in a few lines: where it is, the time, what changed, what is half done and what comes next. If you could not write the file, say that it is **not saved** and give the full page to save by hand.

This saves the guide only. Say so if the report has changes that are still open in Power BI Desktop, because the user must save those there. Change no other file. Do not commit, publish, post or send anything. The full rules are in `../kuchiyose-no-jutsu/docs/handoff.md`. If these files are missing, use the headings Status, Request, Requirements, Files, Decisions, Tried and dropped, Waiting on and Live changes.
