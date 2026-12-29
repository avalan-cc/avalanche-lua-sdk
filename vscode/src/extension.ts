// Avalanche Lua SDK — VS Code entry point.
//
// On activation we pin `Lua.runtime.version` to Lua 5.4, disable the sandboxed
// builtins (`io`, `os`, `package`, `debug`) via `Lua.runtime.builtin`, and hook
// the sibling `definitions/library` folder onto `Lua.workspace.library` so
// sumneko.lua picks up the generated `---@meta` stubs. We then register the four
// Avalanche commands.

import * as vscode from 'vscode';
import * as path from 'path';
import * as fs from 'fs';
import { LiveBridgeClient, auditDiscoveryAcl, readDiscovery, BUNDLED_API_VERSION } from './bridge';
import { LiveDiagnostics } from './diagnostics';

const SCRIPT_NAME_RE = /^(?![. ])[^\\/:*?"<>|\x00-\x1f\x7f-\uffff]{1,64}(?<![. ])$/;
const SANDBOXED_BUILTINS: readonly string[] = ['io', 'os', 'package', 'debug'];

interface State {
    bridge: LiveBridgeClient | null;
    diagnostics: LiveDiagnostics | null;
    output: vscode.OutputChannel;
}

let state: State | null = null;

export function activate(context: vscode.ExtensionContext): void {
    const output = vscode.window.createOutputChannel('Avalanche Lua');
    context.subscriptions.push(output);
    state = { bridge: null, diagnostics: null, output };

    void pinLuaWorkspaceSettings(context, output);

    context.subscriptions.push(
        vscode.commands.registerCommand('avalanche.newScript', () => cmdNewScript(context, output)),
        vscode.commands.registerCommand('avalanche.runFileInGame', () => cmdRunFileInGame(output)),
        vscode.commands.registerCommand('avalanche.reloadScriptInGame', () => cmdReloadScriptInGame(output)),
        vscode.commands.registerCommand('avalanche.toggleLiveDiagnostics', () => cmdToggleLiveDiagnostics(output)),
    );

    context.subscriptions.push({
        dispose: () => {
            state?.diagnostics?.dispose();
            state?.bridge?.dispose();
            state = null;
        },
    });
}

export function deactivate(): void {
    state?.diagnostics?.dispose();
    state?.bridge?.dispose();
    state = null;
}

async function pinLuaWorkspaceSettings(
    context: vscode.ExtensionContext,
    output: vscode.OutputChannel,
): Promise<void> {
    const lua = vscode.workspace.getConfiguration('Lua');

    if (lua.get<string>('runtime.version') !== 'Lua 5.4') {
        try {
            await lua.update('runtime.version', 'Lua 5.4', vscode.ConfigurationTarget.Workspace);
        } catch (err) {
            output.appendLine(`could not set Lua.runtime.version: ${(err as Error).message}`);
        }
    }

    const builtin = (lua.get<Record<string, string>>('runtime.builtin') ?? {}) as Record<string, string>;
    let changed = false;
    for (const name of SANDBOXED_BUILTINS) {
        if (builtin[name] !== 'disable') {
            builtin[name] = 'disable';
            changed = true;
        }
    }
    if (changed) {
        try {
            await lua.update('runtime.builtin', builtin, vscode.ConfigurationTarget.Workspace);
        } catch (err) {
            output.appendLine(`could not update Lua.runtime.builtin: ${(err as Error).message}`);
        }
    }

    const libPath = path.join(context.extensionPath, '..', 'definitions', 'library');
    if (fs.existsSync(libPath)) {
        const current = (lua.get<string[]>('workspace.library') ?? []).slice();
        if (!current.includes(libPath)) {
            current.push(libPath);
            try {
                await lua.update('workspace.library', current, vscode.ConfigurationTarget.Workspace);
            } catch (err) {
                output.appendLine(`could not update Lua.workspace.library: ${(err as Error).message}`);
            }
        }
    }
}

function getConfig(): { pipeDiscoveryPath: string; rateLimitPerSecond: number; manifestUrl: string } {
    const cfg = vscode.workspace.getConfiguration('avalancheLua');
    return {
        pipeDiscoveryPath: cfg.get<string>('pipeDiscoveryPath') ?? '%LOCALAPPDATA%\\Avalanche\\livebridge.json',
        rateLimitPerSecond: cfg.get<number>('rateLimitPerSecond') ?? 10,
        manifestUrl: cfg.get<string>('manifestUrl') ?? '',
    };
}

async function ensureBridge(output: vscode.OutputChannel): Promise<LiveBridgeClient> {
    if (!state) throw new Error('extension state not initialised');
    if (state.bridge && state.bridge.isConnected()) return state.bridge;

    const { pipeDiscoveryPath, rateLimitPerSecond } = getConfig();
    const warning = auditDiscoveryAcl(pipeDiscoveryPath);
    if (warning) {
        output.appendLine(`live bridge ACL warning: ${warning}`);
        void vscode.window.showWarningMessage(`Avalanche live bridge: ${warning}`);
    }

    try {
        const discovery = readDiscovery(pipeDiscoveryPath);
        if (Math.abs(discovery.api_version - BUNDLED_API_VERSION) > 1) {
            const msg = `Avalanche: bridge api_version ${discovery.api_version} differs from bundled ${BUNDLED_API_VERSION} by more than 1 — features may misbehave.`;
            output.appendLine(msg);
            void vscode.window.showWarningMessage(msg);
        }
    } catch (err) {
        output.appendLine(`live bridge discovery warning: ${(err as Error).message}`);
    }

    const bridge = new LiveBridgeClient({ discoveryPath: pipeDiscoveryPath, rateLimitPerSecond });
    bridge.on('error', (err: Error) => output.appendLine(`bridge error: ${err.message}`));
    bridge.on('close', () => output.appendLine('bridge closed'));
    await bridge.connect();
    state.bridge = bridge;
    output.appendLine('bridge connected');
    return bridge;
}

async function cmdNewScript(context: vscode.ExtensionContext, output: vscode.OutputChannel): Promise<void> {
    const folders = vscode.workspace.workspaceFolders;
    if (!folders || folders.length === 0) {
        void vscode.window.showErrorMessage('Avalanche: open a workspace folder before scaffolding a script.');
        return;
    }
    const scriptName = await vscode.window.showInputBox({
        prompt: 'Script name (used in --@name header and filename)',
        validateInput: (v) => (/^[A-Za-z0-9_\-]+$/.test(v) ? null : 'use letters, digits, underscore, dash only'),
    });
    if (!scriptName) return;

    const templatePath = path.join(context.extensionPath, 'templates', 'new-script.lua');
    let template: string;
    try {
        template = fs.readFileSync(templatePath, 'utf8');
    } catch (err) {
        output.appendLine(`cannot read template: ${(err as Error).message}`);
        void vscode.window.showErrorMessage(`Avalanche: cannot read template (${(err as Error).message})`);
        return;
    }

    const rendered = template.replace('__NAME__', scriptName);
    const target = vscode.Uri.joinPath(folders[0].uri, `${scriptName}.lua`);
    try {
        await vscode.workspace.fs.stat(target);
        void vscode.window.showErrorMessage(`Avalanche: ${target.fsPath} already exists.`);
        return;
    } catch {
        // file does not exist — good
    }
    await vscode.workspace.fs.writeFile(target, Buffer.from(rendered, 'utf8'));
    const doc = await vscode.workspace.openTextDocument(target);
    const editor = await vscode.window.showTextDocument(doc);

    const text = doc.getText();
    const nameMarker = '--@name';
    const idx = text.indexOf(nameMarker);
    if (idx >= 0) {
        const pos = doc.positionAt(idx + nameMarker.length + 1);
        editor.selection = new vscode.Selection(pos, doc.lineAt(pos.line).range.end);
        editor.revealRange(new vscode.Range(pos, pos));
    }
}

async function cmdRunFileInGame(output: vscode.OutputChannel): Promise<void> {
    const editor = vscode.window.activeTextEditor;
    if (!editor || editor.document.languageId !== 'lua') {
        void vscode.window.showErrorMessage('Avalanche: open a Lua file first.');
        return;
    }
    try {
        const bridge = await ensureBridge(output);
        const name = path.basename(editor.document.fileName, path.extname(editor.document.fileName));
        if (!SCRIPT_NAME_RE.test(name)) {
            void vscode.window.showErrorMessage(
                `Avalanche: "${name}" cannot be sent: rename the file to plain ASCII, 64 characters at most.`,
            );
            return;
        }
        const res = await bridge.pushScript(name, editor.document.getText());
        if (!res.ok) {
            output.appendLine(`${name}.lua: ${res.error ?? 'unknown error'}`);
            output.show(true);
            void vscode.window.showErrorMessage(`Avalanche: ${name}.lua failed to load. See the Avalanche output.`);
        } else {
            void vscode.window.showInformationMessage(`Avalanche: ${name}.lua is running in the game.`);
        }
    } catch (err) {
        output.appendLine(`runFileInGame: ${(err as Error).message}`);
        void vscode.window.showErrorMessage(`Avalanche: ${(err as Error).message}`);
    }
}

async function cmdReloadScriptInGame(output: vscode.OutputChannel): Promise<void> {
    const editor = vscode.window.activeTextEditor;
    let suggested: string | undefined;
    if (editor && editor.document.languageId === 'lua') {
        const match = editor.document.getText().match(/^--@name\s+([A-Za-z0-9_\-]+)/m);
        if (match) suggested = match[1];
    }
    const name = await vscode.window.showInputBox({
        prompt: 'Script --@name to reload',
        value: suggested,
        validateInput: (v) => (v && v.trim().length > 0 ? null : 'name is required'),
    });
    if (!name) return;
    try {
        const bridge = await ensureBridge(output);
        const res = await bridge.reloadByName(name.trim());
        if (!res.ok) {
            output.appendLine(`${name.trim()}: ${res.error ?? 'unknown error'}`);
            output.show(true);
            void vscode.window.showErrorMessage(`Avalanche: reloading ${name.trim()} failed. See the Avalanche output.`);
        } else {
            void vscode.window.showInformationMessage(`Avalanche: reloaded ${name}.`);
        }
    } catch (err) {
        output.appendLine(`reloadScriptInGame: ${(err as Error).message}`);
        void vscode.window.showErrorMessage(`Avalanche: ${(err as Error).message}`);
    }
}

async function cmdToggleLiveDiagnostics(output: vscode.OutputChannel): Promise<void> {
    if (!state) return;
    try {
        const bridge = await ensureBridge(output);
        if (!state.diagnostics) state.diagnostics = new LiveDiagnostics(bridge);
        const enabled = await state.diagnostics.toggle();
        void vscode.window.showInformationMessage(
            enabled ? 'Avalanche: live diagnostics ON' : 'Avalanche: live diagnostics OFF',
        );
    } catch (err) {
        output.appendLine(`toggleLiveDiagnostics: ${(err as Error).message}`);
        void vscode.window.showErrorMessage(`Avalanche: ${(err as Error).message}`);
    }
}
