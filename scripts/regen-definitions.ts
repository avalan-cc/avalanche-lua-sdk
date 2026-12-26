#!/usr/bin/env node
// Regenerates `definitions/library/<namespace>.d.lua` from the Lua API manifest.
//
// Invoked by the sync-definitions GitHub workflow after it has fetched the
// manifest to a local path.
//
//   npx tsx scripts/regen-definitions.ts <path-to-manifest.json>
//
// Output shape mirrors the apigen's LuaLS emitter: `---@meta`, class docs on
// the namespace table, `---@param` / `---@return` on each function, `---@field`
// on class properties. Not every edge case the Python apigen handles, but
// enough for LuaLS to type-check scripts against.

import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

interface Param { name: string; type: string; description?: string }
interface FunctionEntry {
    name: string; kind: "fn" | "method" | "ctor";
    doc?: string; params?: Param[];
    returns?: Array<string | { name?: string; type: string; description?: string }>;
    deprecated?: string | null;
}
interface PropEntry { name: string; kind: "prop"; type: string; doc?: string; readonly?: boolean }
interface ConstEntry { name: string; kind: "const"; type?: string; value?: string; doc?: string }
interface EventEntry { name: string; kind: "event"; doc?: string; params?: Param[] }
interface ClassEntry {
    name: string;
    doc?: string;
    members?: Array<FunctionEntry | PropEntry | ConstEntry>;
}
interface Namespace {
    name: string;
    doc?: string;
    functions?: FunctionEntry[];
    classes?: ClassEntry[];
    events?: EventEntry[];
    constants?: ConstEntry[];
}
interface Manifest { api_version: number | string; namespaces: Namespace[] }

const __dirname = dirname(fileURLToPath(import.meta.url));
const manifestPath = process.argv[2];
if (!manifestPath) {
    console.error("usage: regen-definitions.ts <manifest.json>");
    process.exit(2);
}

const manifest = JSON.parse(readFileSync(resolve(manifestPath), "utf8")) as Manifest;
if (!manifest || !Array.isArray(manifest.namespaces)) {
    console.error("regen-definitions: manifest has no namespaces array");
    process.exit(2);
}

const libraryDir = resolve(__dirname, "..", "definitions", "library");
rmSync(libraryDir, { recursive: true, force: true });
mkdirSync(libraryDir, { recursive: true });

function docLines(doc: string | undefined): string[] {
    if (!doc) return [];
    return doc.split(/\r?\n/).map((line) => `---${line.length ? line : ""}`);
}

function luaType(t: string): { type: string; optional: boolean } {
    if (t.endsWith("?")) return { type: t.slice(0, -1) || "any", optional: true };
    return { type: t, optional: false };
}

function returnLines(fn: FunctionEntry): string[] {
    const out: string[] = [];
    for (const r of fn.returns ?? []) {
        if (typeof r === "string") out.push(`---@return ${r}`);
        else out.push(`---@return ${r.type}${r.name ? ` ${r.name}` : ""}${r.description ? ` ${r.description}` : ""}`);
    }
    return out;
}

function paramLines(fn: FunctionEntry): { lines: string[]; names: string[] } {
    const lines: string[] = [];
    const names: string[] = [];
    for (const p of fn.params ?? []) {
        const { type, optional } = luaType(p.type);
        lines.push(`---@param ${p.name} ${type}${optional ? "?" : ""}${p.description ? ` ${p.description}` : ""}`);
        names.push(p.name);
    }
    return { lines, names };
}

function emitFunction(ownerExpr: string, sep: ".", fn: FunctionEntry): string[] {
    const out: string[] = [];
    out.push(...docLines(fn.doc));
    const { lines, names } = paramLines(fn);
    out.push(...lines, ...returnLines(fn));
    if (fn.deprecated) out.push(`---@deprecated${fn.deprecated ? ` ${fn.deprecated}` : ""}`);
    out.push(`function ${ownerExpr}${sep}${fn.name}(${names.join(", ")}) end`, "");
    return out;
}

function emitMethod(ownerExpr: string, fn: FunctionEntry): string[] {
    // Lua `:` methods take an implicit `self`; the manifest does not list it.
    return emitFunction(ownerExpr, ":", fn);
}

function emitClass(ns: Namespace, cls: ClassEntry): string[] {
    const out: string[] = [];
    out.push(...docLines(cls.doc));
    out.push(`---@class ${cls.name}`);
    const members = cls.members ?? [];
    const props: PropEntry[] = members.filter((m): m is PropEntry => m.kind === "prop");
    for (const p of props) {
        const { type } = luaType(p.type);
        out.push(`---@field ${p.readonly ? "" : ""}${p.name} ${type}${p.doc ? ` ${p.doc}` : ""}`);
    }
    out.push(`${cls.name} = {}`, "");
    for (const m of members) {
        if (m.kind === "ctor") {
            const { lines, names } = paramLines(m as FunctionEntry);
            out.push(...docLines((m as FunctionEntry).doc));
            out.push(...lines, `---@return ${cls.name}`);
            out.push(`function ${cls.name}.new(${names.join(", ")}) end`, "");
        } else if (m.kind === "method") {
            out.push(...emitMethod(cls.name, m as FunctionEntry));
        } else if (m.kind === "fn") {
            out.push(...emitFunction(cls.name, ".", m as FunctionEntry));
        } else if (m.kind === "const") {
            const c = m as ConstEntry;
            out.push(...docLines(c.doc));
            if (c.type) out.push(`---@type ${c.type}`);
            out.push(`${cls.name}.${c.name} = ${c.value ?? "nil"}`, "");
        }
    }
    return out;
}

function emitNamespace(ns: Namespace): string {
    const out: string[] = ["---@meta", ""];
    out.push(...docLines(ns.doc));
    out.push(`---@class ${ns.name}lib`);
    for (const c of ns.constants ?? []) {
        if (c.type) out.push(`---@field ${c.name} ${c.type}${c.doc ? ` ${c.doc}` : ""}`);
    }
    out.push(`${ns.name} = {}`, "");

    for (const c of ns.constants ?? []) {
        out.push(...docLines(c.doc));
        if (c.type) out.push(`---@type ${c.type}`);
        out.push(`${ns.name}.${c.name} = ${c.value ?? "nil"}`, "");
    }

    for (const fn of ns.functions ?? []) out.push(...emitFunction(ns.name, ".", fn));

    for (const ev of ns.events ?? []) {
        out.push(...docLines(ev.doc));
        const paramList = (ev.params ?? []).map((p) => `${p.name}: ${luaType(p.type).type}`).join(", ");
        out.push(`---@type Event`);
        out.push(`---@field on fun(self: Event, handler: fun(${paramList}))`);
        out.push(`${ns.name}.${ev.name} = nil`, "");
    }

    for (const cls of ns.classes ?? []) out.push(...emitClass(ns, cls));

    return out.join("\n");
}

let count = 0;
for (const ns of manifest.namespaces) {
    const text = emitNamespace(ns);
    writeFileSync(resolve(libraryDir, `${ns.name}.d.lua`), text);
    count += 1;
}
console.log(`[regen-definitions] wrote ${count} namespace files to ${libraryDir}`);
console.log(`[regen-definitions] api_version=${manifest.api_version}`);
