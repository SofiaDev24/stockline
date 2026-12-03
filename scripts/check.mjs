// Verification used locally (node scripts/check.mjs) and in CI.
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const file = process.argv[2] || 'index.html';
const html = readFileSync(file, 'utf8');
const errors = [];
const need = (ok, msg) => { if (!ok) errors.push(msg); };

need(/^<!doctype html>/i.test(html.trimStart()), 'Missing <!doctype html>');
need(/<html[^>]*\blang=/i.test(html), '<html> needs a lang attribute');
need(/<title>[^<]+<\/title>/i.test(html), 'Missing <title>');
need(/<meta[^>]+viewport/i.test(html), 'Missing viewport meta tag');

const scripts = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]);
need(scripts.length > 0, 'No inline script found');
scripts.forEach((code, i) => {
  try { new vm.Script(code, { filename: `${file}#script${i + 1}` }); }
  catch (e) { errors.push(`Syntax error in inline script ${i + 1}: ${e.message}`); }
});

const secret = /(ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----)/;
need(!secret.test(html), 'Possible secret found in the HTML');

if (errors.length) {
  console.error(errors.map((e) => 'x ' + e).join('\n'));
  process.exit(1);
}
console.log(`OK ${file}: structure, ${scripts.length} inline script(s) and secret scan passed`);