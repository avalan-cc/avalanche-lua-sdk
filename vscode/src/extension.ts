import * as vscode from 'vscode';
import * as path from 'path';
import * as fs from 'fs';

export function activate(context: vscode.ExtensionContext) {
    const cfg = vscode.workspace.getConfiguration('luaSdk');
    const override = cfg.get<string>('definitionsPath');
    const siblingLib = path.join(context.extensionPath, '..', 'definitions', 'library');
    const libPath = override && override.length > 0 ? override : siblingLib;
    if (!fs.existsSync(libPath)) return;
    const lua = vscode.workspace.getConfiguration('Lua');
    const current = (lua.get<string[]>('workspace.library') ?? []).slice();
    if (!current.includes(libPath)) {
        current.push(libPath);
        void lua.update('workspace.library', current, vscode.ConfigurationTarget.Workspace);
    }
    if (lua.get<string>('runtime.version') !== 'Lua 5.4') {
        void lua.update('runtime.version', 'Lua 5.4', vscode.ConfigurationTarget.Workspace);
    }
}

export function deactivate() {}
