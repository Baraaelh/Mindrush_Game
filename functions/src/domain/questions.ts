import * as fs from 'node:fs';
import * as path from 'node:path';
import type { PrivateQuestion } from './types';

interface BankEntry {
  id: string;
  category: string;
  difficulty: string;
  prompt: string;
  options: string[];
  correctIndex: number;
  explanation?: string;
}

const cache = new Map<string, BankEntry[]>();

/** Loads `data/questions_<lang>.json` (synced from the app at build time). */
export function loadBank(languageCode: string, dataDir?: string): BankEntry[] {
  const key = `${dataDir ?? ''}|${languageCode}`;
  const hit = cache.get(key);
  if (hit) return hit;
  const dir = dataDir ?? path.join(__dirname, '..', '..', 'data');
  const raw = JSON.parse(
    fs.readFileSync(path.join(dir, `questions_${languageCode}.json`), 'utf8'),
  ) as { questions: BankEntry[] };
  const valid = raw.questions.filter(
    (q) =>
      Array.isArray(q.options) &&
      q.options.length === 4 &&
      new Set(q.options).size === 4 &&
      Number.isInteger(q.correctIndex) &&
      q.correctIndex >= 0 &&
      q.correctIndex < 4,
  );
  cache.set(key, valid);
  return valid;
}

function shuffle<T>(items: T[], random: () => number): T[] {
  const a = [...items];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

/** Random questions for a match, with shuffled options and answer keys. */
export function pickQuestions(
  bank: BankEntry[],
  count: number,
  category: string | null,
  random: () => number = Math.random,
): PrivateQuestion[] {
  const pool = shuffle(
    bank.filter((q) => category === null || q.category === category),
    random,
  );
  return pool.slice(0, count).map((q) => {
    const order = shuffle([0, 1, 2, 3], random);
    return {
      id: q.id,
      prompt: q.prompt,
      options: order.map((i) => q.options[i]),
      correctIndex: order.indexOf(q.correctIndex),
      explanation: q.explanation ?? '',
      category: q.category,
      difficulty: q.difficulty,
    };
  });
}
