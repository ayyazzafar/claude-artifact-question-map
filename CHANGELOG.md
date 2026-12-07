# Changelog

Newest first. Bump `VERSION` with every change, add a line here, then rebuild and republish your maps.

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
