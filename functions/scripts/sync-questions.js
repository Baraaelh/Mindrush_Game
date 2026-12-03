// Copies the question bank from the app so client and server share one
// source. The server keeps the answer keys; multiplayer clients never get them.
const fs = require('node:fs');
const path = require('node:path');

const src = path.join(__dirname, '..', '..', 'app', 'assets', 'questions');
const dest = path.join(__dirname, '..', 'data');
fs.mkdirSync(dest, { recursive: true });
for (const lang of ['en', 'ar']) {
  fs.copyFileSync(path.join(src, `questions_${lang}.json`), path.join(dest, `questions_${lang}.json`));
}
console.log('Synced question bank into functions/data');
