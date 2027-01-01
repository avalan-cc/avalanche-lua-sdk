#!/usr/bin/env node
// Writes snapshot/manifest.json from the published API manifest, so a packed server answers offline.
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const url = process.env.AVL_MANIFEST_URL ?? 'https://cdn.avalanche.pub/api/lua/manifest/latest.json';
const out = resolve(dirname(fileURLToPath(import.meta.url)), '..', 'snapshot', 'manifest.json');

const res = await fetch(url);
if (!res.ok) {
    console.error(`fetch-snapshot: ${url} answered ${res.status}`);
    process.exit(1);
}
const manifest = await res.json();
if (!Array.isArray(manifest?.namespaces) || manifest.namespaces.length === 0) {
    console.error('fetch-snapshot: the manifest has no namespaces');
    process.exit(1);
}
mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, JSON.stringify(manifest));
console.log(`fetch-snapshot: api_version=${manifest.api_version}, ${manifest.namespaces.length} namespaces -> ${out}`);
