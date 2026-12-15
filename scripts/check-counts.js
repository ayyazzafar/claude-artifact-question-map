#!/usr/bin/env node
// v2.90 self-check: the Dock badge must equal the current workspace's Inbox plus the "elsewhere" line.
// Loads the real window.__QM_COUNTS from logic.js and checks it against the Inbox's own rules (logic.js render():
// unreadAll = answered && !read && !done; needs drafts = unsent drafts on cards that are not done or read).
// Run: node scripts/check-counts.js
const fs = require('fs'), path = require('path'), vm = require('vm'), assert = require('assert');
const ctx = { window: {} }; vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, '..', 'logic.js'), 'utf8'), ctx);
const counts = ctx.window.__QM_COUNTS; assert.strictEqual(typeof counts, 'function', '__QM_COUNTS missing from logic.js');

const tree = { t1: 'main', t2: 'money', t3: 'kids', t4: 'money' };
const wsOf = c => tree[c.tree];
const card = (id, t, o) => Object.assign({ id, tree: t, status: 'answered', read: false, done: false, drafts: [] }, o);
const d = (sent) => ({ id: Math.random().toString(36).slice(2), sent: !!sent, text: 'x' });

// What one workspace's Inbox shows, written the way render() builds it.
const inboxOf = (cards, ws) => { const mine = cards.filter(c => wsOf(c) === ws);
  return mine.filter(c => c.status === 'answered' && !c.read && !c.done).length + mine.filter(c => !c.done && !c.read).reduce((n, c) => n + c.drafts.filter(x => !x.sent).length, 0); };

function check(name, cards, wantBadge){
  const r = counts(cards, wsOf);
  if(wantBadge !== undefined) assert.strictEqual(r.badge, wantBadge, name + ': badge');
  for(const ws of new Set(Object.values(tree))){
    const here = inboxOf(cards, ws);
    const elsewhere = Object.keys(r.per).filter(w => w !== ws).reduce((n, w) => n + r.per[w].ur + r.per[w].dr, 0);
    assert.strictEqual(here + elsewhere, r.badge, name + ': Inbox of ' + ws + ' (' + here + ') + elsewhere (' + elsewhere + ') != badge ' + r.badge);
    assert.strictEqual(here, (r.per[ws] ? r.per[ws].ur + r.per[ws].dr : 0), name + ': per-workspace count for ' + ws);
  }
  return r;
}

// 15 Dec 2026 bug: the only open item was an unsent draft in "Money"; the General Inbox was empty but the badge said 1.
const bug = check('draft only in Money', [card('a', 't2', { read: true, drafts: [] }), card('b', 't4', { status: 'waiting', drafts: [d(false)] })], 1);
assert.deepStrictEqual(JSON.parse(JSON.stringify(bug.per)), { money: { ur: 0, dr: 1 } });

check('mixed', [
  card('1', 't1'), card('2', 't1', { read: true }), card('3', 't1', { done: true, drafts: [d(false)] }),
  card('4', 't2', { drafts: [d(false), d(true)] }), card('5', 't2', { read: true, drafts: [d(false)] }),
  card('6', 't3', { status: 'waiting' }), card('7', 't3', { drafts: [d(false), d(false)] }), card('8', 't4'),
], 7);
check('empty', [], 0);

// random states
for(let i = 0; i < 500; i++){
  const cards = []; const n = Math.floor(Math.random() * 30);
  for(let j = 0; j < n; j++) cards.push(card('r' + j, 't' + (1 + Math.floor(Math.random() * 4)), {
    status: ['answered', 'waiting', 'failed'][Math.floor(Math.random() * 3)], read: Math.random() < .4, done: Math.random() < .2,
    drafts: Array.from({ length: Math.floor(Math.random() * 3) }, () => d(Math.random() < .5)) }));
  check('random ' + i, cards);
}
console.log('counts ok: badge = this Inbox + elsewhere line, for every workspace');
