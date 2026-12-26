#!/usr/bin/env node
import { readFileSync, writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const manifestPath = process.argv[2];
if (!manifestPath) { console.error('usage: sync-definitions.mjs <manifest.json>'); process.exit(1); }

const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
const libraryDir = resolve(__dirname, '..', 'definitions', 'library');
rmSync(libraryDir, { recursive: true, force: true });
mkdirSync(libraryDir, { recursive: true });

for (const ns of manifest.namespaces ?? []) {
    const lines = [`---@meta ${ns.name}`, ''];
    if (ns.description) lines.push(`-- ${ns.description}`);
    lines.push(`${ns.name} = {}`);
    for (const fn of ns.functions ?? []) {
        for (const p of fn.params ?? []) lines.push(`---@param ${p.name} ${p.type}${p.optional ? '?' : ''}${p.description ? ` ${p.description}` : ''}`);
        for (const r of fn.returns ?? []) lines.push(`---@return ${r.type}${r.name ? ` ${r.name}` : ''}${r.description ? ` ${r.description}` : ''}`);
        if (fn.deprecated) lines.push(`---@deprecated ${fn.deprecated}`);
        const sig = (fn.params ?? []).map(p => p.name).join(', ');
        lines.push(`function ${ns.name}.${fn.name}(${sig}) end`, '');
    }
    writeFileSync(resolve(libraryDir, `${ns.name}.lua`), lines.join('\n'));
}
console.log(`wrote ${(manifest.namespaces ?? []).length} namespace files to ${libraryDir}`);
