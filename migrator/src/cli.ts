#!/usr/bin/env node
import { readFileSync, writeFileSync, statSync, readdirSync, copyFileSync, existsSync } from 'node:fs';
import { resolve, join, extname } from 'node:path';
import { transform, type Report } from './transform.js';
import { loadLegacyMap } from './legacyMap.js';

interface Args {
    paths: string[];
    dryRun: boolean;
    write: boolean;
    stdin: boolean;
    reportPath: string | null;
    mapPath: string | null;
    noManifest: boolean;
    noRequires: boolean;
    help: boolean;
}

function parseArgs(argv: string[]): Args {
    const args: Args = {
        paths: [],
        dryRun: false,
        write: false,
        stdin: false,
        reportPath: null,
        mapPath: null,
        noManifest: false,
        noRequires: false,
        help: false,
    };
    for (let i = 0; i < argv.length; i++) {
        const a = argv[i]!;
        switch (a) {
            case '--dry-run': args.dryRun = true; break;
            case '--write': args.write = true; break;
            case '--stdin': args.stdin = true; break;
            case '--report': args.reportPath = argv[++i] ?? null; break;
            case '--map': args.mapPath = argv[++i] ?? null; break;
            case '--no-manifest': args.noManifest = true; break;
            case '--no-requires': args.noRequires = true; break;
            case '-h':
            case '--help': args.help = true; break;
            default:
                if (a.startsWith('--')) throw new Error(`unknown flag: ${a}`);
                args.paths.push(a);
        }
    }
    if (!args.write && !args.stdin) args.dryRun = true;
    return args;
}

function usage(): string {
    return [
        'avl-migrate <path...> [options]',
        '',
        'Rewrites Avalanche Lua v1 scripts into v2.',
        '',
        'Options:',
        '  --dry-run         Print the diff, do not write. (default when neither --write nor --stdin)',
        '  --write           Write changes in place, back up each file as <file>.bak.',
        '  --stdin           Read from stdin, write result to stdout.',
        '  --report <path>   Write JSON change report to <path>.',
        '  --map <path>      Override the legacy-map JSON path.',
        '  --no-manifest     Skip -- @name / @api / @permission header injection.',
        '  --no-requires     Skip "local events = require(\'events\')" injection.',
        '  -h, --help        Show this help.',
    ].join('\n');
}

function* walk(root: string): Generator<string> {
    const st = statSync(root);
    if (st.isFile()) {
        if (extname(root).toLowerCase() === '.lua') yield root;
        return;
    }
    if (st.isDirectory()) {
        for (const entry of readdirSync(root, { withFileTypes: true })) {
            if (entry.name.startsWith('.')) continue;
            if (entry.name === 'node_modules') continue;
            yield* walk(join(root, entry.name));
        }
    }
}

async function readStream(stream: NodeJS.ReadableStream): Promise<string> {
    const chunks: Buffer[] = [];
    for await (const c of stream) chunks.push(Buffer.isBuffer(c) ? c : Buffer.from(c as string));
    return Buffer.concat(chunks).toString('utf8');
}

interface FileOutcome {
    path: string;
    changed: boolean;
    report: Report;
}

function processSource(src: string, filePath: string | undefined, mapPath: string | null, noManifest: boolean, noRequires: boolean) {
    const map = mapPath ? loadLegacyMap(mapPath) : loadLegacyMap();
    return transform(src, {
        filePath,
        map,
        addManifest: !noManifest,
        addRequires: !noRequires,
    });
}

function main(): void {
    let args: Args;
    try {
        args = parseArgs(process.argv.slice(2));
    } catch (err) {
        process.stderr.write(`${(err as Error).message}\n\n${usage()}\n`);
        process.exit(2);
        return;
    }

    if (args.help) {
        process.stdout.write(`${usage()}\n`);
        return;
    }

    if (args.stdin) {
        readStream(process.stdin).then((src) => {
            const r = processSource(src, undefined, args.mapPath, args.noManifest, args.noRequires);
            process.stdout.write(r.source);
            if (args.reportPath) writeFileSync(resolve(args.reportPath), JSON.stringify([r.report], null, 2));
            else if (!process.stdout.isTTY) { /* stdout mode */ }
        }).catch((err) => { process.stderr.write(`${(err as Error).message}\n`); process.exit(1); });
        return;
    }

    if (args.paths.length === 0) {
        process.stderr.write(`no input paths; use --stdin or pass a .lua file / directory\n\n${usage()}\n`);
        process.exit(2);
        return;
    }

    const outcomes: FileOutcome[] = [];
    for (const p of args.paths) {
        const abs = resolve(p);
        for (const file of walk(abs)) {
            const src = readFileSync(file, 'utf8');
            const r = processSource(src, file, args.mapPath, args.noManifest, args.noRequires);
            const changed = r.source !== src;
            outcomes.push({ path: file, changed, report: r.report });
            if (args.write && changed) {
                const backupPath = `${file}.bak`;
                if (!existsSync(backupPath)) copyFileSync(file, backupPath);
                writeFileSync(file, r.source);
                process.stdout.write(`wrote ${file} (changes=${r.report.changes.length}, backup=${backupPath})\n`);
            } else if (args.dryRun) {
                const n = r.report.changes.length;
                if (n > 0) {
                    process.stdout.write(`-- ${file}: ${n} change${n === 1 ? '' : 's'}\n`);
                    for (const c of r.report.changes.slice(0, 50)) {
                        process.stdout.write(`   L${c.line} ${c.kind}: ${c.before.slice(0, 60)}  ->  ${c.after.slice(0, 60)}\n`);
                    }
                    if (r.report.changes.length > 50) {
                        process.stdout.write(`   ... (${r.report.changes.length - 50} more; use --report)\n`);
                    }
                }
            }
        }
    }

    if (args.reportPath) {
        const payload = outcomes.map((o) => o.report);
        writeFileSync(resolve(args.reportPath), JSON.stringify(payload, null, 2));
        process.stdout.write(`report written to ${args.reportPath}\n`);
    }

    const changedCount = outcomes.filter((o) => o.changed).length;
    const totalChanges = outcomes.reduce((n, o) => n + o.report.changes.length, 0);
    process.stdout.write(`\n${args.write ? 'wrote' : 'would change'} ${changedCount}/${outcomes.length} file${outcomes.length === 1 ? '' : 's'}, ${totalChanges} total change${totalChanges === 1 ? '' : 's'}\n`);
}

main();
