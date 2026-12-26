import { loadLegacyMap, escapeRegex, type LegacyMap, type ChannelSetter } from './legacyMap.js';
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

export type SpanKind = 'code' | 'string' | 'comment';

export interface Span {
    start: number;
    end: number;
    kind: SpanKind;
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

export function scanSpans(src: string): Span[] {
    const spans: Span[] = [];
    let i = 0;
    let codeStart = 0;

    const flushCode = (end: number): void => {
        if (end > codeStart) spans.push({ start: codeStart, end, kind: 'code' });
    };

    while (i < src.length) {
        const ch = src[i]!;

        if (ch === '-' && src[i + 1] === '-') {
            flushCode(i);
            const start = i;
            i += 2;
            if (src[i] === '[') {
                let eq = 0;
                let j = i + 1;
                while (j < src.length && src[j] === '=') { eq++; j++; }
                if (src[j] === '[') {
                    i = j + 1;
                    const closer = ']' + '='.repeat(eq) + ']';
                    const idx = src.indexOf(closer, i);
                    i = idx === -1 ? src.length : idx + closer.length;
                    spans.push({ start, end: i, kind: 'comment' });
                    codeStart = i;
                    continue;
                }
            }
            const nl = src.indexOf('\n', i);
            i = nl === -1 ? src.length : nl;
            spans.push({ start, end: i, kind: 'comment' });
            codeStart = i;
            continue;
        }

        if (ch === '[') {
            let eq = 0;
            let j = i + 1;
            while (j < src.length && src[j] === '=') { eq++; j++; }
            if (src[j] === '[') {
                flushCode(i);
                const start = i;
                i = j + 1;
                const closer = ']' + '='.repeat(eq) + ']';
                const idx = src.indexOf(closer, i);
                i = idx === -1 ? src.length : idx + closer.length;
                spans.push({ start, end: i, kind: 'string' });
                codeStart = i;
                continue;
            }
        }

        if (ch === '"' || ch === "'") {
            flushCode(i);
            const start = i;
            const quote = ch;
            i++;
            while (i < src.length) {
                const c = src[i]!;
                if (c === '\\') { i += 2; continue; }
                if (c === '\n') break;
                if (c === quote) { i++; break; }
                i++;
            }
            spans.push({ start, end: i, kind: 'string' });
            codeStart = i;
            continue;
        }

        i++;
    }

    flushCode(src.length);
    return spans;
}

function rewriteCodeSpans(src: string, fn: (codeText: string, codeStart: number) => string): string {
    const spans = scanSpans(src);
    let out = '';
    for (const sp of spans) {
        const slice = src.slice(sp.start, sp.end);
        out += sp.kind === 'code' ? fn(slice, sp.start) : slice;
    }
    return out;
}

function applyNamespaceRenames(src: string, map: LegacyMap, changes: Change[]): string {
    return rewriteCodeSpans(src, (chunk, chunkStart) => {
        let out = chunk;
        for (const rn of map.namespaces) {
            const re = new RegExp(`(^|[^A-Za-z0-9_\\.])${escapeRegex(rn.old)}(?=\\.|\\s*[\\[\\(:])`, 'g');
            out = out.replace(re, (_match, pre: string, offset: number) => {
                changes.push({
                    line: lineOfOffset(src, chunkStart + offset + pre.length),
                    kind: 'namespace_rename',
                    before: `${rn.old}`,
                    after: `${rn.new}`,
                });
                return `${pre}${rn.new}`;
            });
        }
        return out;
    });
}

function applyUiRenames(src: string, map: LegacyMap, changes: Change[]): string {
    return rewriteCodeSpans(src, (chunk, chunkStart) => {
        let out = chunk;
        for (const rn of map.ui_renames) {
            const re = new RegExp(`(^|[^A-Za-z0-9_\\.])${escapeRegex(rn.old)}\\b`, 'g');
            out = out.replace(re, (_m, pre: string, offset: number) => {
                changes.push({
                    line: lineOfOffset(src, chunkStart + offset + pre.length),
                    kind: 'ui_rename',
                    before: rn.old,
                    after: rn.new,
                });
                return `${pre}${rn.new}`;
            });
        }
        return out;
    });
}

interface SetterMatch {
    cs: ChannelSetter;
    start: number;
    lead: string;
    indent: string;
    valueStart: number;
}

function applyChannelSetters(src: string, map: LegacyMap, changes: Change[], usedEvents: Set<string>): string {
    const spans = scanSpans(src);
    const matches: SetterMatch[] = [];

    for (const sp of spans) {
        if (sp.kind !== 'code') continue;
        const chunk = src.slice(sp.start, sp.end);
        for (const cs of map.channel_setters) {
            const re = new RegExp(`(^|\\n)([ \\t]*)${escapeRegex(cs.old)}\\s*=\\s*`, 'g');
            let m: RegExpExecArray | null;
            while ((m = re.exec(chunk)) !== null) {
                const abs = sp.start + m.index;
                const lead = m[1]!;
                if (lead === '' && abs > 0 && src[abs - 1] !== '\n') continue;
                matches.push({
                    cs,
                    start: abs,
                    lead,
                    indent: m[2]!,
                    valueStart: abs + m[0].length,
                });
            }
        }
    }

    matches.sort((a, b) => a.start - b.start);

    let out = '';
    let cursor = 0;
    for (const match of matches) {
        if (match.start < cursor) continue;
        out += src.slice(cursor, match.start);
        usedEvents.add('events');
        const before = `${match.cs.old} = ...`;
        const after = `local ${match.cs.handle} = events.${match.cs.event}:on(...)`;
        changes.push({
            line: lineOfOffset(src, match.start + match.lead.length),
            kind: 'channel_setter',
            before,
            after,
        });
        out += `${match.lead}${match.indent}local ${match.cs.handle} = events.${match.cs.event}:on(`;
        const { consumed, closed } = consumeValueExpression(src, match.valueStart);
        out += closed;
        cursor = match.valueStart + consumed;
    }
    out += src.slice(cursor);

    for (const cs of map.channel_setters) {
        if (!cs.unset) continue;
        const unsetName = cs.unset;
        const handle = cs.handle;
        out = rewriteCodeSpans(out, (chunk, chunkStart) => {
            const unsetRe = new RegExp(`${escapeRegex(unsetName)}\\s*\\(\\s*\\)`, 'g');
            return chunk.replace(unsetRe, (_m: string, offset: number) => {
                changes.push({
                    line: lineOfOffset(src, chunkStart + offset),
                    kind: 'channel_unset',
                    before: `${unsetName}()`,
                    after: `${handle}:off()`,
                });
                return `${handle}:off()`;
            });
        });
    }

    return out;
}

function consumeValueExpression(src: string, start: number): { consumed: number; closed: string } {
    let bracketDepth = 0;
    let blockDepth = 0;
    let expectingDo = false;
    let i = start;
    let inString: '"' | "'" | null = null;
    let inLongBracket = false;
    let longBracketLevel = 0;

    const openers = '([{';
    const closers = ')]}';

    const consumedSpan = (): string => {
        const inner = src.slice(start, i).replace(/[\s;]+$/, '');
        return inner + ')';
    };

    const isWordBoundary = (pos: number): boolean => {
        if (pos < 0 || pos >= src.length) return true;
        const c = src[pos]!;
        return !/[A-Za-z0-9_]/.test(c);
    };
    const matchKeywordAt = (pos: number, kw: string): boolean => {
        if (src.slice(pos, pos + kw.length) !== kw) return false;
        if (!isWordBoundary(pos - 1)) return false;
        if (!isWordBoundary(pos + kw.length)) return false;
        return true;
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
            if (src[i + 2] === '[') {
                let eq = 0;
                let j = i + 3;
                while (j < src.length && src[j] === '=') { eq++; j++; }
                if (src[j] === '[') {
                    i = j + 1;
                    const closer = ']' + '='.repeat(eq) + ']';
                    const idx = src.indexOf(closer, i);
                    i = idx === -1 ? src.length : idx + closer.length;
                    continue;
                }
            }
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
        if (openers.includes(ch)) { bracketDepth++; i++; continue; }
        if (closers.includes(ch)) {
            if (bracketDepth === 0 && blockDepth === 0) break;
            if (bracketDepth > 0) bracketDepth--;
            i++;
            continue;
        }

        if (/[A-Za-z_]/.test(ch) && isWordBoundary(i - 1)) {
            if (matchKeywordAt(i, 'function')) { blockDepth++; expectingDo = false; i += 8; continue; }
            if (matchKeywordAt(i, 'if')) { blockDepth++; expectingDo = false; i += 2; continue; }
            if (matchKeywordAt(i, 'for')) { blockDepth++; expectingDo = true; i += 3; continue; }
            if (matchKeywordAt(i, 'while')) { blockDepth++; expectingDo = true; i += 5; continue; }
            if (matchKeywordAt(i, 'repeat')) { blockDepth++; expectingDo = false; i += 6; continue; }
            if (matchKeywordAt(i, 'do')) {
                if (expectingDo) { expectingDo = false; i += 2; continue; }
                blockDepth++; i += 2; continue;
            }
            if (matchKeywordAt(i, 'end')) {
                if (blockDepth > 0) { blockDepth--; i += 3; continue; }
                break;
            }
            if (matchKeywordAt(i, 'until')) {
                if (blockDepth > 0) { blockDepth--; i += 5; continue; }
                break;
            }
        }

        if (bracketDepth === 0 && blockDepth === 0) {
            if (ch === ',' || ch === ';') break;
            if (ch === '\n') {
                const rest = src.slice(i + 1);
                if (/^\s*(local|if|for|while|repeat|function|return|end|else|elseif|until|do|break|goto)\b/.test(rest)) break;
                if (/^\s*[A-Za-z_][A-Za-z0-9_\.]*\s*(=|:|\(|\.)/.test(rest)) break;
                i++;
                continue;
            }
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
    const spans = scanSpans(src);
    let end = 0;
    for (const sp of spans) {
        if (sp.kind === 'comment') {
            end = sp.end;
            continue;
        }
        if (sp.kind === 'code') {
            const content = src.slice(sp.start, sp.end);
            if (/^\s*$/.test(content)) {
                end = sp.end;
                continue;
            }
            break;
        }
        break;
    }
    return Math.min(end, src.length);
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
