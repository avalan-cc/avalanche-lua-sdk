// Streams `script_error` events from the live bridge into the VS Code Problems
// panel. The bridge emits an object shaped like `ScriptErrorPayload`; we map
// each to a single `vscode.Diagnostic` on either the script's source file (when
// known) or the active editor as a fallback.

import * as vscode from 'vscode';
import * as path from 'path';
import * as fs from 'fs';
import { LiveBridgeClient, ScriptErrorPayload } from './bridge';

const EVENT = 'script_error';
const MAX_DIAGNOSTICS_PER_URI = 128;

export class LiveDiagnostics implements vscode.Disposable {
    private readonly collection: vscode.DiagnosticCollection;
    private handler: ((payload: unknown) => void) | null = null;
    private active = false;

    constructor(private readonly bridge: LiveBridgeClient) {
        this.collection = vscode.languages.createDiagnosticCollection('avalanche-lua');
    }

    get isActive(): boolean {
        return this.active;
    }

    async enable(): Promise<void> {
        if (this.active) return;
        this.handler = (payload) => this.onScriptError(payload as ScriptErrorPayload);
        this.bridge.on(`event:${EVENT}`, this.handler);
        try {
            await this.bridge.subscribe(EVENT);
        } catch (err) {
            this.bridge.off(`event:${EVENT}`, this.handler);
            this.handler = null;
            throw err;
        }
        this.active = true;
    }

    async disable(): Promise<void> {
        if (!this.active) return;
        if (this.handler) {
            this.bridge.off(`event:${EVENT}`, this.handler);
            this.handler = null;
        }
        try {
            await this.bridge.unsubscribe(EVENT);
        } catch {
            // ignore: we clear local state regardless
        }
        this.collection.clear();
        this.active = false;
    }

    async toggle(): Promise<boolean> {
        if (this.active) {
            await this.disable();
            return false;
        }
        await this.enable();
        return true;
    }

    private onScriptError(payload: ScriptErrorPayload | undefined): void {
        if (!payload || typeof payload.message !== 'string') return;
        const uri = this.resolveUri(payload);
        if (!uri) return;
        const line = Math.max(0, (payload.line ?? 1) - 1);
        const col = Math.max(0, (payload.column ?? 1) - 1);
        const range = new vscode.Range(line, col, line, col + 1);
        const diag = new vscode.Diagnostic(range, payload.message, vscode.DiagnosticSeverity.Error);
        diag.source = 'avalanche';
        if (payload.script) diag.code = payload.script;
        const existing = this.collection.get(uri) ?? [];
        const key = `${diag.range.start.line}:${diag.message}`;
        if (existing.some(d => `${d.range.start.line}:${d.message}` === key)) return;
        const next = [...existing, diag];
        const capped = next.length > MAX_DIAGNOSTICS_PER_URI
            ? next.slice(next.length - MAX_DIAGNOSTICS_PER_URI)
            : next;
        this.collection.set(uri, capped);
    }

    private resolveUri(payload: ScriptErrorPayload): vscode.Uri | null {
        if (payload.file && payload.file.length > 0) {
            if (path.isAbsolute(payload.file)) return vscode.Uri.file(payload.file);
            const folders = vscode.workspace.workspaceFolders ?? [];
            if (folders.length > 0) {
                for (const folder of folders) {
                    const candidate = vscode.Uri.joinPath(folder.uri, payload.file);
                    if (fs.existsSync(candidate.fsPath)) return candidate;
                }
                return vscode.Uri.joinPath(folders[0].uri, payload.file);
            }
        }
        const active = vscode.window.activeTextEditor;
        if (active && active.document.languageId === 'lua') return active.document.uri;
        return null;
    }

    dispose(): void {
        void this.disable();
        this.collection.dispose();
    }
}
