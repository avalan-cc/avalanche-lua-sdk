import { loadLegacyMap, escapeRegex, type LegacyMap } from './legacyMap.js';
import { ensureHeader } from './manifest.js';

export type ChangeKind =
    | 'namespace_rename'
    | 'channel_setter'
    | 'channel_unset'
    | 'ui_rename'
    | 'manifest_header'
    | 'require_add';

export interface Change {
    line: number;
    kind: ChangeKind;
    before: string;
    after: string;
}

export interface Warning {
    line: number;
    kind: string;
    message: string;
}

export interface Report {
    file: string;
    changes: Change[];
    warnings: Warning[];
}

export interface TransformOptions {
    filePath?: string;
    map?: LegacyMap;
    addManifest?: boolean;
    addRequires?: boolean;
}

export interface TransformResult {
    source: string;
    report: Report;
}

function lineOfOffset(src: string, offset: number): number {
    let line = 1;
    for (let i = 0; i < offset && i < src.length; i++) if (src.charCodeAt(i) === 10) line++;
    return line;
}

function stripOneLine(s: string): string {
    const nl = s.indexOf('\n');
    return (nl === -1 ? s : s.slice(0, nl)).replace(/\r$/, '').trim();
}

function applyNamespaceRenames(src: string, map: LegacyMap, changes: Change[]): string {
    let out = src;
    for (const rn of map.namespaces) {
        const re = new RegExp(`(^|[^A-Za-z0-9_\\.])${escapeRegex(rn.old)}(?=\\.|\\s*[\\[\\(:])`, 'g');
        out = out.replace(re, (_match, pre: string, offset: number) => {
            changes.push({
                line: lineOfOffset(out, offset),
                kind: 'namespace_rename',
                before: `${rn.old}`,
                after: `${rn.new}`,
            });
            return `${pre}${rn.new}`;
        });
    }
    return out;
}

function applyUiRenames(src: string, map: LegacyMap, changes: Change[]): string {
    let out = src;
    for (const rn of map.ui_renames) {
        const re = new RegExp(`(^|[^A-Za-z0-9_\\.])${escapeRegex(rn.old)}\\b`, 'g');
        out = out.replace(re, (_m, pre: string, offset: number) => {
            changes.push({
                line: lineOfOffset(out, offset),
                kind: 'ui_rename',
                before: rn.old,
                after: rn.new,
            });
            return `${pre}${rn.new}`;
        });
    }
    return out;
}

function applyChannelSetters(src: string, map: LegacyMap, changes: Change[], usedEvents: Set<string>): string {
    let out = src;
    for (const cs of map.channel_setters) {
        const assignRe = new RegExp(`(^|\\n)([ \\t]*)${escapeRegex(cs.old)}\\s*=\\s*`, 'g');
        out = out.replace(assignRe, (_m, lead: string, indent: string, offset: number) => {
            usedEvents.add('events');
            const before = `${cs.old} = ...`;
            const after = `local ${cs.handle} = events.${cs.event}:on(...)`;
            changes.push({
                line: lineOfOffset(out, offset + lead.length),
                kind: 'channel_setter',
                before,
                after,
            });
            return `${lead}${indent}local ${cs.handle} = events.${cs.event}:on(`;
        });

        if (cs.unset) {
            const unsetRe = new RegExp(`${escapeRegex(cs.unset)}\\s*\\(\\s*\\)`, 'g');
            out = out.replace(unsetRe, (_m, offset: number) => {
                changes.push({
                    line: lineOfOffset(out, offset),
                    kind: 'channel_unset',
                    before: `${cs.unset}()`,
                    after: `${cs.handle}:off()`,
                });
                return `${cs.handle}:off()`;
            });
        }
    }

    out = closeSetterAssignments(out);
    return out;
}

function closeSetterAssignments(src: string): string {
    const marker = /local\s+_[A-Za-z0-9_]+\s*=\s*events\.[A-Za-z0-9_]+:on\(/g;
    let out = '';
    let i = 0;
    let m: RegExpExecArray | null;
    marker.lastIndex = 0;
    while ((m = marker.exec(src)) !== null) {
        const start = m.index + m[0].length;
        out += src.slice(i, start);
        const { consumed, closed } = consumeValueExpression(src, start);
        out += closed;
        i = start + consumed;
        marker.lastIndex = i;
    }
    out += src.slice(i);
    return out;
}

function consumeValueExpression(src: string, start: number): { consumed: number; closed: string } {
    let depth = 0;
    let i = start;
    let inString: '"' | "'" | null = null;
    let inLongBracket = false;
    let longBracketLevel = 0;

    const openers = '([{';
    const closers = ')]}';
    const tokenEnders = /[,;\n]|\bend\b|\buntil\b|\belseif\b|\belse\b|\bthen\b|\bdo\b|\breturn\b/;

    const consumedSpan = (): string => {
        const inner = src.slice(start, i).replace(/[\s;]+$/, '');
        return inner + ')';
    };

    while (i < src.length) {
        const ch = src[i]!;
        if (inString) {
            if (ch === '\\') { i += 2; continue; }
            if (ch === inString) { inString = null; i++; continue; }
            if (ch === '\n') { inString = null; i++; continue; }
            i++; continue;
        }
        if (inLongBracket) {
            if (ch === ']') {
                let eq = 0;
                let j = i + 1;
                while (j < src.length && src[j] === '=') { eq++; j++; }
                if (eq === longBracketLevel && src[j] === ']') {
                    inLongBracket = false;
                    i = j + 1;
                    continue;
                }
            }
            i++; continue;
        }
        if (ch === '-' && src[i + 1] === '-') {
            const nl = src.indexOf('\n', i);
            if (nl === -1) { i = src.length; break; }
            i = nl; continue;
        }
        if (ch === '"' || ch === "'") { inString = ch as '"' | "'"; i++; continue; }
        if (ch === '[') {
            let eq = 0;
            let j = i + 1;
            while (j < src.length && src[j] === '=') { eq++; j++; }
            if (src[j] === '[') {
                inLongBracket = true;
                longBracketLevel = eq;
                i = j + 1;
                continue;
            }
        }
        if (openers.includes(ch)) { depth++; i++; continue; }
        if (closers.includes(ch)) {
            if (depth === 0) {
                break;
            }
            depth--;
            i++;
            continue;
        }
        if (depth === 0) {
            if (ch === ',' || ch === ';') break;
            if (ch === '\n') {
                const rest = src.slice(i + 1);
                if (/^\s*(local|if|for|while|repeat|function|return|end|else|elseif|until|do|break|goto)\b/.test(rest)) break;
                if (/^\s*[A-Za-z_][A-Za-z0-9_\.]*\s*(=|:|\(|\.)/.test(rest)) break;
                i++;
                continue;
            }
            if (tokenEnders.test(ch)) break;
        }
        i++;
    }

    const consumed = i - start;
    return { consumed, closed: consumedSpan() };
}

function ensureRequires(src: string, usedEvents: Set<string>, changes: Change[]): string {
    if (usedEvents.size === 0) return src;
    const toAdd: string[] = [];
    for (const ns of usedEvents) {
        const re = new RegExp(`\\brequire\\s*\\(?\\s*['"]${ns}['"]`);
        if (re.test(src)) continue;
        const varRe = new RegExp(`\\blocal\\s+${ns}\\b`);
        if (varRe.test(src)) continue;
        toAdd.push(`local ${ns} = require('${ns}')`);
        changes.push({ line: 1, kind: 'require_add', before: '', after: `local ${ns} = require('${ns}')` });
    }
    if (toAdd.length === 0) return src;

    const headerEnd = findHeaderEnd(src);
    const prefix = src.slice(0, headerEnd);
    const rest = src.slice(headerEnd);
    const sep = prefix.endsWith('\n') ? '' : '\n';
    return `${prefix}${sep}${toAdd.join('\n')}\n${rest}`;
}

function findHeaderEnd(src: string): number {
    const lines = src.split('\n');
    let offset = 0;
    for (const line of lines) {
        if (/^\s*--/.test(line) || /^\s*$/.test(line)) {
            offset += line.length + 1;
            continue;
        }
        break;
    }
    return Math.min(offset, src.length);
}

function detectUsedNamespacesFromChanges(changes: Change[]): Set<string> {
    const used = new Set<string>();
    for (const c of changes) {
        if (c.kind === 'channel_setter' || c.kind === 'channel_unset') used.add('events');
        if (c.kind === 'ui_rename') used.add('ui');
        if (c.kind === 'namespace_rename') {
            const head = c.after.split('.')[0];
            if (head) used.add(head);
        }
    }
    return used;
}

const AUTO_REQUIRE_NAMESPACES = new Set(['events']);

export function transform(source: string, options: TransformOptions = {}): TransformResult {
    const map = options.map ?? loadLegacyMap();
    const addManifest = options.addManifest !== false;
    const addRequires = options.addRequires !== false;

    const changes: Change[] = [];
    const warnings: Warning[] = [];

    let out = source;

    out = applyUiRenames(out, map, changes);

    const usedEvents = new Set<string>();
    out = applyChannelSetters(out, map, changes, usedEvents);

    out = applyNamespaceRenames(out, map, changes);

    const allUsed = detectUsedNamespacesFromChanges(changes);
    for (const u of allUsed) if (AUTO_REQUIRE_NAMESPACES.has(u)) usedEvents.add(u);

    if (addManifest) {
        const header = ensureHeader(out, options.filePath, map);
        if (header.inserted) {
            out = header.newSource;
            changes.push({
                line: 1,
                kind: 'manifest_header',
                before: '',
                after: stripOneLine(header.newSource),
            });
        }
    }

    if (addRequires) {
        out = ensureRequires(out, usedEvents, changes);
    }

    return {
        source: out,
        report: {
            file: options.filePath ?? '<stdin>',
            changes,
            warnings,
        },
    };
}
