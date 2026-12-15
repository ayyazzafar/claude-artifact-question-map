# Changelog

Newest first. Bump `VERSION` with every change, add a line here, then rebuild and republish your maps.

## 2.91 (15 Dec 2026)
- **Relay (opt-in).** Build with `--relay`. Then only one window sends questions to Claude: the one switched on in **Settings → Real-time (relay)** (*This window sends questions to Claude*), saved on that device only and Off by default. Every other window (phone, another computer) saves its question with `relay: 'wait'`; the relay window sends waiting questions from the last 3 days one at a time, 1.5 s apart, and marks each `relay: 'sent'` with `relaySentAt`. Retry and quote-reply work from any window signed in; the "Claude isn't listening" toast is not shown in relay maps.
- First used by hand on one map on 11 Dec 2026; now in the engine. Works next to `--wake-files` (2.89): wake files ping the session for any waiting card, the relay sends the actual comment.
- Maps built without `--relay` behave exactly as 2.90.

## 2.90 (15 Dec 2026)
- **Badge matches the Inboxes.** The Dock badge counted unsent drafts in every workspace, but the line under the Inbox headline only named unread answers elsewhere, so a draft in another workspace showed on the badge with nothing pointing to it. That line now counts both ("1 to send in Money", "2 unread and 1 to send in 2 other workspaces") and is a link: tap it to open that workspace's Inbox (the one with the most, if several).
- Badge, each Inbox and that line now share one count (`window.__QM_COUNTS` in `logic.js`). `node scripts/check-counts.js` checks that badge = this Inbox + the line, for every workspace.

## 2.89 (11 Dec 2026)
- **Install button.** Outside the installed app, the map now offers to install itself: a one-time toast per device and a **Settings → App** row (*Install as an app*, or *Open the app* once installed). Uses `claude.use('desktop').install`.
- **Cross-device wake (opt-in).** Build with `--wake-files [MAP_ID]`. The installed desktop app then asks for the `full-access` permission too, and writes one small file per waiting card (and per draft marked Sent in the last 10 minutes) to `~/.question-map/<MAP_ID>/waiting/`. `scripts/wake-watch.sh` runs inside the answering session and wakes it when a new file appears, so questions asked on a phone or another computer reach it within seconds.
- New `scripts/`: `wake-watch.sh` (zero-token watcher, `--once` mode, lock and alive marker), `watcher-alarm.sh` (macOS notification when a question waits but the watcher is down) and `sessionstart-hook.sh` (re-arms the watcher after a restart).
- PLAYBOOK: "Questions from other devices" explains why this is needed and what doesn't work.
- Maps built without `--wake-files` behave exactly as before, apart from the install offer.

## 2.88 (7 Dec 2026)
- PLAYBOOK: "If questions stop reaching your session": after a restart, republish the map with a tiny edit from the answering session to get its local watch back. The `wake: no_address` field is about cloud sessions only. Docs only, no rebuild needed.

## 2.87 (29 Nov 2026)
- Clean up old comments from inside the map: **Settings → Housekeeping → 🧹 Delete 1 old comment**, with a live "N left" counter.
  - Each tap deletes one named comment thread (never a card). Fast taps queue up and run one at a time; when Claude asks to slow down, the page pauses (1.5 s, doubling to 20 s) and retries, so no tap is wasted.
  - The list lives in `meta/cleanup` (`ids`, `done`, `added`). Every new thread the page opens is added automatically; threads younger than 30 minutes are skipped, so an unanswered question is never deleted. The thread can also add old thread ids itself.
  - The row only shows when there is something in the list. The Settings sheet stays open while you tap.
- Deletes are one per tap on purpose: the runtime forbids bulk or automatic comment deletes.

## 2.82 (25 Nov 2026)
- Desktop app support. Publish with the `desktop` capability, then pick **Install as app** in the artifact's menu (Claude desktop app). Inside the installed app the map:
  - shows the unread count on its Dock icon (no permission needed);
  - after one **Turn on** tap, shows the count in the macOS menu bar (Windows: system tray) and sends a notification for each new answer while the window is in the background.
- `build.py` adds the `claude-artifacts-manifest` tag listing the `notifications` and `menu-bar` permissions.
- Outside the installed app (browser, artifact panel, phone) nothing changes.

## 2.81 (24 Nov 2026)
- Fix "Updated NaNd ago": card times now accept ISO date strings (like `2026-11-24T05:10:07Z`) and numeric strings as well as ms numbers. Cards written that way by other sessions also sort and count as new correctly.

## 2.80 (22 Nov 2026)
- Moved into its own repo so every Claude session builds maps from one source.
- `build.py` reads the version from `VERSION` and takes an optional `--maps` file (your list of maps) instead of a fixed path.
- The answering-rules line inside each question now points to `PLAYBOOK.md` in this repo.
- Demo data in the template uses neutral names.

## Before 2.80
Versions 2.0 to 2.79 (30 Oct to 21 Nov 2026) were built inside a private repo. Highlights: tree of question cards with Markdown answers, ready-to-copy drafts with Sent tracking, unread and seen state synced across devices, workspaces and folders, search, Focus mode, phone layout, image attachments, quote replies, and a fallback for the comment-thread limit.
