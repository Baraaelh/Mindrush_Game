import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as path from 'node:path';
import {
  generateCode,
  isAdvanceDue,
  nextHost,
  normalizeCode,
  pointsFor,
  rankMembers,
  responseTime,
} from '../../domain/logic';
import { loadBank, pickQuestions } from '../../domain/questions';
import type { Member, Room } from '../../domain/types';

test('points: base plus speed bonus, never negative', () => {
  assert.equal(pointsFor(true, 0, 15000), 150);
  assert.equal(pointsFor(true, 7500, 15000), 125);
  assert.equal(pointsFor(true, 20000, 15000), 100);
  assert.equal(pointsFor(false, 0, 15000), 0);
});

test('response time trusts the client within limits', () => {
  // Slow network: client says 3 s, server saw 4 s -> 3 s (fair to client).
  assert.equal(responseTime(3000, 4000, 15000), 3000);
  // Cheat attempt: client claims 0 ms but server saw 10 s -> clamped to 8.5 s.
  assert.equal(responseTime(0, 10000, 15000), 8500);
  // Never above the duration, garbage falls back to server time.
  assert.equal(responseTime(99999, 1000, 15000), 15000);
  assert.equal(responseTime(Number.NaN, 4000, 15000), 4000);
});

const room = (over: Partial<Room>): Room => ({
  code: 'ABCDEF', hostUid: 'h', phase: 'lobby', stateVersion: 1, languageCode: 'en',
  settings: { questionCount: 5, category: null, maxPlayers: 6, questionDurationMs: 15000, revealMs: 3000, countdownMs: 3000 },
  memberCount: 2, createdAt: 0, expiresAt: 1e15, round: -1, roundCount: 5, question: null,
  questionStartedAt: null, deadline: null, phaseEndsAt: null, answeredCount: 0, reveal: null, standings: null,
  ...over,
});

test('advance is due only after deadlines (+ grace for answers)', () => {
  assert.equal(isAdvanceDue(room({ phase: 'lobby' }), 1e12), false);
  assert.equal(isAdvanceDue(room({ phase: 'countdown', phaseEndsAt: 1000 }), 999), false);
  assert.equal(isAdvanceDue(room({ phase: 'countdown', phaseEndsAt: 1000 }), 1000), true);
  assert.equal(isAdvanceDue(room({ phase: 'question', deadline: 1000 }), 1100), false);
  assert.equal(isAdvanceDue(room({ phase: 'question', deadline: 1000 }), 1000 + 800), true);
});

const member = (uid: string, over: Partial<Member> = {}): Member => ({
  uid, displayName: uid, avatarKey: 'wave', joinedAt: 0, ready: true, score: 0,
  correctCount: 0, totalResponseMs: 0, answeredRound: -1, ...over,
});

test('host passes to the earliest-joined remaining member', () => {
  const ms = [member('h', { joinedAt: 1 }), member('b', { joinedAt: 3 }), member('a', { joinedAt: 2 })];
  assert.equal(nextHost(ms, 'h'), 'a');
  assert.equal(nextHost([member('h')], 'h'), null);
});

test('ranking uses score, correct answers, speed, then join order', () => {
  const st = rankMembers([
    member('slow', { score: 300, correctCount: 3, totalResponseMs: 9000, joinedAt: 1 }),
    member('fast', { score: 300, correctCount: 3, totalResponseMs: 5000, joinedAt: 2 }),
    member('top', { score: 400, correctCount: 3, totalResponseMs: 9000, joinedAt: 3 }),
    member('twin', { score: 300, correctCount: 3, totalResponseMs: 9000, joinedAt: 4 }),
  ]);
  assert.deepEqual(st.map((s) => [s.uid, s.rank]), [['top', 1], ['fast', 2], ['slow', 3], ['twin', 3]]);
});

test('room codes avoid ambiguous characters and normalize input', () => {
  for (let i = 0; i < 200; i++) assert.match(generateCode(), /^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{6}$/);
  assert.equal(normalizeCode(' k7q2xm '), 'K7Q2XM');
  assert.equal(normalizeCode('K7Q2X0'), null);
  assert.equal(normalizeCode(42), null);
});

test('questions: category filter, shuffled options keep the answer', () => {
  const bank = loadBank('en', path.join(__dirname, '..', '..', '..', 'data'));
  assert.equal(bank.length, 60);
  const qs = pickQuestions(bank, 10, 'science');
  assert.equal(qs.length, 10);
  assert.ok(qs.every((q) => q.category === 'science'));
  const mars = qs.find((q) => q.id === 'sci-01')!;
  assert.equal(mars.options[mars.correctIndex], 'Mars');
  assert.equal(pickQuestions(bank, 20, null).length, 20);
});
