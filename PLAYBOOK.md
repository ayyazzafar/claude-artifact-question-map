# Question Map playbook (for the Claude session that answers)

This is for the Claude session that answers the map. Every question asked on a map ends with a line pointing here.

## How a question reaches you

1. The owner types a question on a card and presses Ask.
2. The page writes a database document `nodes/<id>` with `status: "pending"` and posts a "Send to Claude" comment on the artifact:
   `Question Map question (node <id>, under <parentId|top>, tree <treeId> "<tree name>"): <text>`
3. If your session watches the artifact, the comment wakes it. Read it with `ArtifactComments read`.

### If questions stop reaching your session

After a Claude restart, the session's watch on the map can drop ("Stopped watching … connection lost"). Then "Send to Claude" wakes some other session, often a cloud session that has none of your notes.

**Fix (30 seconds):** from the session that should answer, republish the map with a tiny edit, for example `edit_version` that adds or fixes the `<meta name="claude:search">` line. A session gets its local watch from its own publish, and the next Send to Claude wakes it again.

- **Ignore the `wake` field.** `watch` and every publish return `wake: not_armed / no_address` on a local session. That field is about cloud sessions only, so don't troubleshoot it.
- **Don't toggle Remote Control.** It doesn't help.
- **Test it** with a throwaway page if unsure: publish it from the session, press Send to Claude on it, and see if the session wakes.

### Questions from other devices (cross-device wake, v2.89)

**What we found:**
- A "Send to Claude" comment only wakes the session on the computer whose Claude desktop app sent it. A question asked from a phone, a tablet or a second computer lands in the database but pings nobody.
- A background "relay" window (an open copy of the map that forwards other devices' questions with `sendToClaude`) does not work. The runtime refuses it with `claude_unavailable`: send to Claude is allowed only from the viewer's own gesture.
- Asking from inside the installed desktop app doesn't ping the session either.

**What works: wake files.**
1. Build with `--wake-files [MAP_ID]` (MAP_ID defaults to a slug of the title; the build prints the folder). Republish.
2. On the computer where the answering session runs, install the map as a desktop app (Settings → App → Install as an app) and keep it open; the menu bar item keeps it alive. Tap **Turn on** once and allow full access.
3. The app now keeps one file per waiting card in `~/.question-map/<MAP_ID>/waiting/<card id>.json` (`{id, q, at}`) and deletes it once the card is answered. A draft marked Sent in the last 10 minutes gets a file too, named `sent-<card id>-<draft index>.json`.
4. In the answering session, start the watcher with Bash `run_in_background`: `scripts/wake-watch.sh --once <MAP_ID>`. It exits on the first new file, which wakes the session. Or run it without `--once` as a persistent Monitor.
5. On each wake: answer **every** card still `pending` (query the database, not just the one id), log any `sent-…` wake as sent (no reply needed on the card), then start the watcher again.

**After a restart** the watcher is gone. Register `scripts/sessionstart-hook.sh` (set its three values) as a SessionStart hook, so the owning session re-arms it by itself. Optional: run `scripts/watcher-alarm.sh <MAP_ID>` every 60 s from launchd; it shows a macOS notification when a question waits while the watcher is down. Example `~/Library/LaunchAgents/<label>.plist` body: `ProgramArguments` = `/bin/zsh`, `<path>/watcher-alarm.sh`, `<MAP_ID>`; `StartInterval` = `60`. Load it with `launchctl load <plist>`.

A question asked in the session computer's own artifact pane may arrive twice (wake file and comment). Skip a card that is already answered.

## How answering works

1. Research properly before you answer: the repo, your notes and the sources.
2. Write the answer with `ArtifactData update nodes/<id>` (pin `if_version`). Set these in **one** write:
   - `q`: a short, tidy version of the question. Keep the owner's own words in `raw`.
   - `a`: the answer, in Markdown. Lead with the answer.
   - `status: "done"` and `source: "thread"`. A card whose status is still `pending` keeps showing "Waiting for the answer", whatever is in `a`.
3. Reply in the comment thread with one line ("Answered on the card."), then resolve the thread.

### Rules

- **One question, one card.** If a message holds several questions and it was asked at the top of a tree, the pending card becomes one main card that sums up the message, and each question becomes its own child card. Deeper in a tree, the pending card takes the first question and each other question becomes a sibling card (same parent and tree).
- **Messages to send go in `msgs`, never in `a`.** Each item is `{label, to, replyTo, text}`. The page shows a Copy button and a Sent button for each one.
- **Only drafts to send right now.** Never put a draft on the map that has to wait for a date, an event or someone else's reply. Keep it yourself and add it when its time comes.
- **No blanks.** A draft is complete and ready to send: no `[placeholders]`, no TBD.
- **Label guesses** with "(my guess)" or "(my read)".
- **Quote replies:** if the message starts with `> ` lines, `q` is only the owner's own question, never the quoted words.
- **Never delete or overwrite `raw`.** On a quote reply, the `> ` lines in `raw` are what the card shows as "You replied to" and what marks the highlighted text in the parent answer. Delete `raw` and both disappear. When you split a quote reply into sibling or child cards, copy the same `raw` (with its `> ` lines) onto each new card, so each one still shows what it replies to.
- **News on an answered card** goes on a new child card. If anything on the old card is now wrong, fix it at once: strike wrong lines with `~~like this~~`.
- **A draft that's been replaced:** set `cancelled: true`, `cancelReason` and `useInstead` (the id of the card to use) on the old draft, in the same write as the new one.
- **Steps the owner must take** get their own child card (for example "▶ Your step: …"), so they're never hidden inside a long answer.
- **Link related cards** instead of copying their text.

### When the owner presses Sent

The page posts a comment saying which draft was sent. Log it wherever you keep records, change that draft's `label` to start with "✅ sent <time>:", then resolve the thread. No reply is needed on the card.

## Data model (quick reference)

| Collection | What it holds |
|---|---|
| `nodes` | Cards: `q`, `a`, `raw`, `parent` (null = top of the tree), `tree`, `order`, `status`, `source`, `msgs`, `files`, `flag`, `read` |
| `trees`, `workspaces`, `folders` | How cards are grouped |
| `seen` | Which cards have been seen, synced across devices |
| `meta` | Settings, such as the `inbox` list used when the comment-thread limit is reached |

## Limits to know

- An artifact holds about 1,000 comment threads, and each thread about 100 comments (seen in use, not a published number). See "Comment limit" below.
- Database writes to existing documents need `if_version`. If a write fails because the version changed, read the document again and redo the write.
- A batch can hold up to 50 writes.

## Comment limit

Every question and every "draft sent" tap opens a new comment thread. Cards live in the database and have no limit; only threads do.

1. **Reply slots.** When a new thread fails because the artifact is full, the page sends the question as a reply into a thread listed in `meta/inbox` (`{ids: [...]}`, up to 2 tries per question). Seed it early with about 12 old, resolved thread ids (from `ArtifactComments` read). Each holds about 100 replies, so 12 slots give roughly 1,200 extra messages. Never put these ids in `meta/cleanup`.
2. **Cleanup button.** Settings → Housekeeping deletes one thread per tap from `meta/cleanup` (`{ids, done, added}`). The page adds its own new threads; to clear older ones, page through `ArtifactComments` read (about 9 threads per page; a small cheap subagent can collect them), drop the `meta/inbox` ids, and append the rest to `ids` with an `if_version` update.
3. Taps queue and back off on rate limits. Bulk or automatic deletes are not allowed by the runtime, so keep it one tap per thread.
